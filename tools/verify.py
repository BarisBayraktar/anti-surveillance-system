#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Cross-check every TrackerDB domain against independent community lists and
record the result in trackerdb/evidence.json.

    python3 tools/verify.py            # download (cached for 24h) and check
    python3 tools/verify.py --offline  # use the cache only

An entry counts as corroborated when a source lists the domain or a parent
domain ("listed"). A source that only blocks some subdomains is recorded as
"partial". Entries with neither, and without `references` in the TOML, are
reported as UNVERIFIED by tools/build.py.
"""
import json
import sys
import time
import urllib.request
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from trackerdb import ROOT, load  # noqa: E402

CACHE = ROOT / "dist" / ".cache"
HZ = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/{}-onlydomains.txt"
SOURCES = {
    "EasyList": "https://easylist.to/easylist/easylist.txt",
    "EasyPrivacy": "https://easylist.to/easylist/easyprivacy.txt",
    "Peter Lowe": "https://pgl.yoyo.org/adservers/serverlist.php?hostformat=nohtml&showintro=0&mimetype=plaintext",
    "HaGeZi Pro": HZ.format("pro"),
    "HaGeZi native Windows/Office": HZ.format("native.winoffice"),
    "HaGeZi native Apple": HZ.format("native.apple"),
    "HaGeZi native Amazon": HZ.format("native.amazon"),
    "HaGeZi native Samsung": HZ.format("native.samsung"),
    "HaGeZi native Xiaomi": HZ.format("native.xiaomi"),
    "HaGeZi native TikTok": HZ.format("native.tiktok"),
    "HaGeZi native LG webOS": HZ.format("native.lgwebos"),
    "HaGeZi native Roku": HZ.format("native.roku"),
    "HaGeZi native Huawei": HZ.format("native.huawei"),
    "HaGeZi native Oppo/Realme": HZ.format("native.oppo-realme"),
    "HaGeZi native Vivo": HZ.format("native.vivo"),
}


def fetch(name, url, offline):
    CACHE.mkdir(parents=True, exist_ok=True)
    path = CACHE / (name.replace(" ", "_").replace("/", "-") + ".txt")
    fresh = path.exists() and time.time() - path.stat().st_mtime < 86400
    if not fresh and not offline:
        req = urllib.request.Request(url, headers={"User-Agent": "trackerdb-verify"})
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                path.write_bytes(r.read())
        except Exception as e:  # keep going with the other sources
            print(f"  ! {name}: {e}", file=sys.stderr)
    return path.read_text(errors="replace") if path.exists() else ""


def parse(text):
    """Domains from plain, hosts or adblock lists (only whole-host rules)."""
    out = set()
    for line in text.splitlines():
        line = line.strip()
        if not line or line[0] in "!#[":
            continue
        if line.startswith("||"):
            host, _, rest = line[2:].partition("^")
            # skip rules limited to some sites or exceptions
            if "/" in host or "*" in host or "domain=" in rest:
                continue
            out.add(host.lower())
        elif " " not in line and "/" not in line and "." in line:
            out.add(line.lower().lstrip("*."))
        elif line.startswith(("0.0.0.0 ", "127.0.0.1 ")):
            out.add(line.split()[1].lower())
    return out


def main():
    offline = "--offline" in sys.argv
    sets = {}
    for name, url in SOURCES.items():
        sets[name] = parse(fetch(name, url, offline))
        print(f"{name:30} {len(sets[name]):>8} domains")

    evidence = {}
    for e in load():
        d = e["domain"]
        parents = {".".join(d.split(".")[i:]) for i in range(len(d.split(".")) - 1)}
        listed, partial = [], []
        for name, s in sets.items():
            if parents & s:
                listed.append(name)
            elif any(x.endswith("." + d) for x in s):
                partial.append(name)
        evidence[d] = {"listed": listed, "partial": partial}

    out = {"checked": str(date.today()), "sources": SOURCES, "domains": evidence}
    (ROOT / "trackerdb" / "evidence.json").write_text(json.dumps(out, indent=1) + "\n")
    none = [d for d, v in evidence.items() if not v["listed"]]
    print(f"\n{len(evidence) - len(none)}/{len(evidence)} corroborated by at least one source")
    for d in none:
        p = evidence[d]["partial"]
        print(f"  not listed: {d}" + (f"  (partial: {', '.join(p)})" if p else ""))


if __name__ == "__main__":
    main()
