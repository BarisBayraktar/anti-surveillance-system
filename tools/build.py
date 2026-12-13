#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Build every output from TrackerDB (trackerdb/) and the catalog.

    python3 tools/build.py            # warn about unverified entries
    python3 tools/build.py --strict   # fail on them (use in CI)

Outputs
  dist/lists/<name>.domains.txt   Portmaster custom filter list, Pi-hole, NextDNS, RethinkDNS, Blokada
  dist/lists/<name>.hosts         /etc/hosts, Windows hosts, OpenSnitch
  dist/lists/<name>.adblock.txt   uBlock Origin, AdGuard, AdGuard Home, Blokada
  dist/lists/<name>.dnsmasq.conf  dnsmasq / OpenWrt
  dist/lists/<name>.unbound.conf  Unbound / pfSense / OPNsense
  dist/trackerdb.json             full DB + evidence (used by tools/explain.py)
  extension/rules/*.json          declarativeNetRequest rulesets (+ categories.json)
  catalog/ALTERNATIVES.md         from catalog/alternatives.json
"""
import json
import re
import shutil
import tomllib
import struct
import sys
import zlib
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from trackerdb import DB, ROOT, evidence, load, verified  # noqa: E402

DIST = ROOT / "dist" / "lists"
RULES = ROOT / "extension" / "rules"
ICONS = ROOT / "extension" / "icons"
LEVELS = ("light", "moderate", "max")
TRACKING = ("advertising", "analytics", "brokers", "tracking-pixels", "fingerprinting")
# Categories the browser extension blocks (OS/TV telemetry is the DNS layer's job)
BROWSER = TRACKING + ("mobile-sdks",)


def collapse(domains):
    """Unique, sorted, without subdomains already covered by a parent."""
    s = set(domains)
    return sorted(d for d in s if not any(d.endswith("." + p) for p in s if p != d))


def header(name, c="#"):
    return (f"{c} Anti-Surveillance System - {name}\n"
            f"{c} License: GPL-3.0-or-later. Built {date.today()} from TrackerDB.\n"
            f"{c} Why is X blocked?  python3 tools/explain.py X\n")


def write_formats(name, domains):
    DIST.mkdir(parents=True, exist_ok=True)
    domains = collapse(domains)
    h = header(name)
    files = {
        "domains.txt": h + "".join(f"{d}\n" for d in domains),
        "hosts": h + "".join(f"0.0.0.0 {d}\n" for d in domains),
        "adblock.txt": "[Adblock Plus 2.0]\n" + f"! Title: Anti-Surveillance System - {name}\n"
                       + header(name, "!") + "".join(f"||{d}^\n" for d in domains),
        "dnsmasq.conf": h + "".join(f"address=/{d}/#\n" for d in domains),
        "unbound.conf": h + "server:\n" + "".join(
            f'  local-zone: "{d}." always_nxdomain\n' for d in domains),
    }
    for ext, body in files.items():
        (DIST / f"{name}.{ext}").write_text(body)
    return len(domains)


def lists(entries):
    def pick(fn):
        return [e["domain"] for e in entries if fn(e)]
    base = [e for e in entries if not e["opt_in"]]
    out = {}
    for c in sorted({e["category"] for e in base}):
        if c == "telemetry":
            for sub in sorted({e["sub"] for e in base if e["category"] == c}):
                out[f"telemetry-{sub}"] = pick(lambda e: e["category"] == c and e["sub"] == sub)
        else:
            out[c] = pick(lambda e: e["category"] == c and not e["opt_in"])
    has = lambda *p: lambda e: not e["opt_in"] and set(p) & set(e["products"])  # noqa: E731
    out["trackers"] = pick(lambda e: e["category"] in TRACKING)
    out["windows-telemetry"] = pick(lambda e: e["category"] == "telemetry" and "windows" in e["products"])
    out["macos-telemetry"] = pick(lambda e: e["category"] == "telemetry" and "macos" in e["products"])
    out["ios-telemetry"] = pick(lambda e: e["category"] == "telemetry" and "ios" in e["products"])
    out["android-telemetry"] = pick(lambda e: e["category"] in ("mobile-sdks", "oem")
                                    and "android" in e["products"])
    out["bundle-default"] = pick(lambda e: not e["opt_in"])
    out["bundle-desktop"] = pick(has("web", "windows", "macos"))
    out["bundle-mobile"] = pick(has("web", "android", "ios"))
    out["bundle-smart-tv"] = pick(has("smart-tv"))
    for cat, prefix in (("games", "anticheat"), ("drm", "drm")):
        for i, lv in enumerate(LEVELS):
            out[f"{prefix}-{lv}"] = pick(lambda e: e["category"] == cat
                                         and LEVELS.index(e["level"]) <= i)
    return out


def write_rulesets(entries):
    RULES.mkdir(parents=True, exist_ok=True)
    rules, cats = [], {}
    for i, c in enumerate(BROWSER, 1):
        doms = collapse(e["domain"] for e in entries if e["category"] == c)
        if not doms:
            continue
        rules.append({"id": i, "priority": 1, "action": {"type": "block"},
                      "condition": {"requestDomains": doms, "domainType": "thirdParty"}})
        cats[i] = c
    (RULES / "trackers.json").write_text(json.dumps(rules, indent=1) + "\n")
    resources = [{"id": "trackers", "enabled": True, "path": "rules/trackers.json"}]

    params = [p.strip() for p in (DB / "tracking-params.txt").read_text().splitlines()
              if p.strip() and not p.startswith("#")]
    alt = "|".join(re.escape(p) for p in params)
    privacy = [
        {"id": 1, "priority": 1, "action": {"type": "block"},
         "condition": {"resourceTypes": ["ping"]}},
        {"id": 2, "priority": 1,
         "action": {"type": "redirect", "redirect": {"transform": {
             "queryTransform": {"removeParams": params}}}},
         "condition": {"regexFilter": rf"^[^#]*[?&]({alt})=",
                       "resourceTypes": ["main_frame"]}},
        {"id": 3, "priority": 1,
         "action": {"type": "modifyHeaders", "requestHeaders": [
             {"header": "x-client-data", "operation": "remove"}]},
         "condition": {"requestDomains": ["google.com", "googleapis.com", "gstatic.com",
                                          "youtube.com", "doubleclick.net", "googlevideo.com"]}},
    ]
    (RULES / "privacy.json").write_text(json.dumps(privacy, indent=1) + "\n")
    resources.append({"id": "privacy", "enabled": True, "path": "rules/privacy.json"})
    labels = {"privacy": {1: "link-audit pings", 2: "tracking parameters stripped",
                          3: "Google X-Client-Data removed"}}

    # Cookie blocker: strip cookies on third-party requests so they can't be used
    # to recognise you across sites. Frames (logins, 3-D Secure payment pages,
    # embeds) are left alone; tracker frames are blocked by "trackers" anyway.
    cookie_types = ["stylesheet", "script", "image", "font", "object", "xmlhttprequest",
                    "ping", "csp_report", "media", "websocket", "other"]
    (RULES / "cookies.json").write_text(json.dumps([{
        "id": 1, "priority": 1,
        "action": {"type": "modifyHeaders",
                   "requestHeaders": [{"header": "cookie", "operation": "remove"}],
                   "responseHeaders": [{"header": "set-cookie", "operation": "remove"}]},
        "condition": {"domainType": "thirdParty", "resourceTypes": cookie_types}}], indent=1) + "\n")
    resources.append({"id": "cookies", "enabled": True, "path": "rules/cookies.json"})
    labels["cookies"] = {1: "third-party cookies stripped"}

    for rid, cat in (("anticheat", "games"), ("drm", "drm")):
        doms = collapse(e["domain"] for e in entries if e["category"] == cat)
        (RULES / f"{rid}.json").write_text(json.dumps([{
            "id": 1, "priority": 1, "action": {"type": "block"},
            "condition": {"requestDomains": doms}}], indent=1) + "\n")
        resources.append({"id": rid, "enabled": False, "path": f"rules/{rid}.json"})
        labels[rid] = {1: f"{rid} requests"}
    labels["trackers"] = cats
    (RULES / "categories.json").write_text(json.dumps(labels, indent=1) + "\n")

    # Bounce-tracking redirectors (unwrapped by background.js).
    red = tomllib.loads((DB / "redirectors.toml").read_text()).get("redirect", [])
    for r in red:
        if not (r.get("host") and r.get("path", "").startswith("/") and r.get("params")):
            raise SystemExit(f"redirectors.toml: bad entry {r}")
    (RULES / "redirectors.json").write_text(json.dumps(
        [{k: r[k] for k in ("host", "path", "params")} for r in red], indent=1) + "\n")

    # Tracker set for CNAME-uncloaking (Firefox): a first-party subdomain whose
    # CNAME points into one of these is a disguised tracker.
    cname = collapse(e["domain"] for e in entries
                     if not e["opt_in"] and e["category"] in BROWSER)
    (RULES / "cname-targets.json").write_text(json.dumps(cname) + "\n")

    mpath = ROOT / "extension" / "manifest.json"
    m = json.loads(mpath.read_text())
    m["declarative_net_request"] = {"rule_resources": resources}
    mpath.write_text(json.dumps(m, indent=2) + "\n")
    package_extension(m)


COMMON_PERMS = ["declarativeNetRequest", "declarativeNetRequestFeedback", "storage",
                "alarms", "privacy", "webNavigation"]


FIREFOX_EXTRA = ["dns", "webRequest", "webRequestBlocking"]  # CNAME uncloaking


def to_mv2(m):
    """Manifest V3 -> V2: browser_action, host permissions in permissions."""
    m["manifest_version"] = 2
    m["browser_action"] = m.pop("action")
    m["permissions"] = m["permissions"] + m.pop("host_permissions", [])
    return m


def package_extension(base):
    """dist/extension/<target>: same code, target-specific manifest.

    chromium      MV3, service worker            Chrome, Edge, Brave, Cromite ...
    firefox       MV3, event page + dns API      Firefox, LibreWolf, Zen, IceCat
    chromium-mv2  MV2, event page + compat.js    Helium, ungoogled-chromium (MV2 kept)
    firefox-mv2   MV2, event page + dns API      Firefox-based browsers, MV2 install
    """
    src = ROOT / "extension"
    for target in ("chromium", "firefox", "chromium-mv2", "firefox-mv2"):
        out = ROOT / "dist" / "extension" / target
        if out.exists():
            shutil.rmtree(out)
        shutil.copytree(src, out, ignore=shutil.ignore_patterns("manifest.json"))
        m = json.loads(json.dumps(base))
        chromium = target.startswith("chromium")
        m["permissions"] = COMMON_PERMS + ([] if chromium else FIREFOX_EXTRA)
        if chromium:
            m.pop("browser_specific_settings", None)
        if target == "chromium":
            m["background"] = {"service_worker": "background.js"}
        elif target == "firefox":
            m["background"] = {"scripts": ["background.js"]}
        else:
            m = to_mv2(m)
            # compat.js turns MV2 Chromium's callback APIs into promises
            m["background"] = {"scripts": (["compat.js"] if chromium else []) + ["background.js"],
                               "persistent": False}
        (out / "manifest.json").write_text(json.dumps(m, indent=2) + "\n")


LICENSE_CLASSES = [
    ("copyleft", re.compile(r"^(A?GPL|EUPL)")),
    ("weak copyleft", re.compile(r"^(LGPL|MPL|EPL)")),
    ("permissive", re.compile(r"^(MIT|BSD|Apache|ISC|Unlicense|Zlib)")),
    # licenses that restrict who may use the code: not OSI/FSF free software
    ("source available", re.compile(r"^(Anti-Capitalist|MEGA Limited Code)")),
]


def license_cell(a):
    """License text, linked when the entry gives a license_url."""
    return f"[{a['license']}]({a['license_url']})" if a.get("license_url") else a["license"]


def license_class(lic):
    for name, rx in LICENSE_CLASSES:
        if rx.match(lic):
            return name
    return {"source-available": "source available", "proprietary": "proprietary",
            "service": "service", "mixed": "mixed (distribution)"}.get(lic, "unknown")


def write_catalog():
    path = ROOT / "catalog" / "alternatives.json"
    cat = json.loads(path.read_text())
    for c in cat["categories"]:
        for a in c["alternatives"]:
            a["class"] = license_class(a["license"])
    path.write_text(json.dumps(cat, indent=1, ensure_ascii=False) + "\n")

    out = ["# Software alternatives\n",
           "Generated from `catalog/alternatives.json` by `tools/build.py`; the "
           "install guard shows the same data.\n",
           "| Class | Licenses |\n|---|---|",
           "| copyleft | GPL, AGPL, EUPL: improvements must stay free |",
           "| weak copyleft | LGPL, MPL: file/library-level copyleft |",
           "| permissive | MIT, BSD, Apache, ISC: can be made proprietary by others |",
           "| source available | code is readable but not under a free license |",
           "| service | hosted service; clients may be open source |",
           "| proprietary | closed |\n",
           "## Contents\n"]
    out += [f"- [{c['name']}](#{c['id']})" for c in cat["categories"]]
    for c in cat["categories"]:
        out.append(f'\n<a id="{c["id"]}"></a>\n## {c["name"]}\n')
        out.append(f"**Replaces:** {', '.join(c['replaces'])}\n")
        out.append("| | License | Class | Notes |\n|---|---|---|---|")
        for a in c["alternatives"]:
            out.append(f"| [{a['name']}]({a['url']}) | {license_cell(a)} | {a['class']} | "
                       f"{a.get('note', '')} |")
    out.append("\n## Vendors the install guard warns about\n")
    out.append("| Vendor | Example apps | Characteristics | See |\n|---|---|---|---|")
    flags = cat["guard"]["flags"]
    for v in cat["vendors"]:
        fl = ", ".join(flags[f] for f in v.get("flags", []))
        see = ", ".join(f"[{c}](#{c})" for c in v["categories"])
        out.append(f"| {v['name']} | {', '.join(v['apps'])} | {fl} | {see} |")
    (ROOT / "catalog" / "ALTERNATIVES.md").write_text("\n".join(out) + "\n")


REC_BEGIN = "<!-- BEGIN FULL CATALOG: generated by tools/build.py, do not edit by hand -->"
REC_END = "<!-- END FULL CATALOG -->"


def write_recommended():
    """Embed the complete catalog in RECOMMENDED-SOFTWARE.md between markers."""
    path = ROOT / "RECOMMENDED-SOFTWARE.md"
    if not path.exists():
        return
    cat = json.loads((ROOT / "catalog" / "alternatives.json").read_text())
    total = sum(len(c["alternatives"]) for c in cat["categories"])
    out = [REC_BEGIN, "",
           f"## Every recommendation, by category ({len(cat['categories'])} categories, "
           f"{total} alternatives)", "",
           "⭐ marks the recommended pick(s) in each category; the order is the "
           "order the install guard suggests them in.", ""]
    out += [" · ".join(f"[{c['name']}](#rec-{c['id']})" for c in cat["categories"]), ""]
    for c in cat["categories"]:
        out += [f'<a id="rec-{c["id"]}"></a>', f"### {c['name']}", "",
                f"**Replaces:** {', '.join(c['replaces'])}", "",
                "| | License | Class | Notes |", "|---|---|---|---|"]
        for i, a in enumerate(c["alternatives"]):
            # ⭐ = recommended pick: entries with "pick": true, else the first entry
            # any explicit "pick" (true or false) in a category switches off the default
            picks = any("pick" in x for x in c["alternatives"])
            star = " ⭐" if (a.get("pick") if picks else i == 0) else ""
            out.append(f"| [{a['name']}]({a['url']}){star} | {license_cell(a)} | {a['class']} | "
                       f"{a.get('note', '')} |")
        out.append("")
    out.append(REC_END)
    block = "\n".join(out)
    text = path.read_text()
    if REC_BEGIN in text and REC_END in text:
        head, rest = text.split(REC_BEGIN, 1)
        text = head + block + rest.split(REC_END, 1)[1]
    else:
        text = text.rstrip() + "\n\n" + block + "\n"
    path.write_text(text)


def png(size, path):
    rows = []
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            edge = min(x, y, size - 1 - x, size - 1 - y)
            if edge < size // 10:
                px = (20, 20, 24, 0)
            elif abs(x - y) <= max(1, size // 12):
                px = (230, 57, 70, 255)
            else:
                px = (28, 30, 38, 255)
            row += bytes(px)
        rows.append(bytes(row))

    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    path.write_bytes(b"\x89PNG\r\n\x1a\n"
                     + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
                     + chunk(b"IDAT", zlib.compress(b"".join(rows), 9)) + chunk(b"IEND", b""))


def main():
    strict = "--strict" in sys.argv
    entries = load()
    ev = evidence()
    unverified = [e for e in entries if not e["opt_in"] and not verified(e, ev)]
    if ev["checked"] is None:
        print("! trackerdb/evidence.json missing: run tools/verify.py")
    for e in unverified:
        print(f"! UNVERIFIED {e['domain']} ({e['file']}): add references or run tools/verify.py")
    if strict and (unverified or ev["checked"] is None):
        raise SystemExit("strict: unverified entries")

    for name, doms in sorted(lists(entries).items()):
        print(f"{name:22} {write_formats(name, doms):4} domains")

    db = [{k: e[k] for k in e if k != "file"} | {
        "evidence": ev["domains"].get(e["domain"], {}), "source_file": e["file"]}
        for e in entries]
    (ROOT / "dist" / "trackerdb.json").write_text(json.dumps(
        {"built": str(date.today()), "evidence_checked": ev["checked"], "entries": db},
        indent=1) + "\n")

    write_rulesets(entries)
    write_catalog()
    write_recommended()
    ICONS.mkdir(parents=True, exist_ok=True)
    for s in (16, 32, 48, 96, 128):
        png(s, ICONS / f"icon{s}.png")
    reviewed = sum(1 for e in entries if e.get("verified"))
    print(f"{len(entries)} entries, {len(unverified)} unverified, "
          f"{reviewed} maintainer-reviewed; rulesets, catalog, icons written")


if __name__ == "__main__":
    main()
