#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Data-exposure dashboard: one report across the browser extension and your
DNS resolver, sorted by TrackerDB category.

    python3 tools/dashboard.py --extension ass-extension-firefox.json \\
        --adguard http://localhost:3000 --blocky-log integrations/blocky/logs

Sources (use any combination):
  --extension FILE   the extension popup's "Export for dashboard" file (repeatable)
  --adguard URL      AdGuard Home; credentials from AGH_USER / AGH_PASS
  --blocky-log PATH  blocky CSV query log file or directory
  --portmaster [URL] Portmaster (default http://127.0.0.1:817); key from
                     PORTMASTER_API_KEY. Adds "which app contacted what".

Writes a terminal summary and dist/dashboard.html (override with --out).
Nothing is sent anywhere: AdGuard Home is queried on the URL you give.
"""
import argparse
import base64
import html
import json
import os
import re
import sys
import urllib.request
from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OTHER = "other (community lists)"


def load_db():
    p = ROOT / "dist" / "trackerdb.json"
    if not p.exists():
        raise SystemExit("dist/trackerdb.json missing: run python3 tools/build.py")
    return {e["domain"]: e for e in json.loads(p.read_text())["entries"]}


def classify(domain, db):
    parts = domain.lower().rstrip(".").split(".")
    for i in range(len(parts) - 1):
        e = db.get(".".join(parts[i:]))
        if e:
            cat = e["category"] + (f"/{e['sub']}" if e.get("sub") else "")
            return cat, e["owner"]
    return OTHER, None


def from_extension(path):
    data = json.loads(Path(path).read_text())
    if data.get("source") != "extension":
        raise SystemExit(f"{path}: not an extension export")
    return data


def from_adguard(url):
    user, pw = os.environ.get("AGH_USER"), os.environ.get("AGH_PASS")
    req = urllib.request.Request(url.rstrip("/") + "/control/stats")
    if user and pw:
        req.add_header("Authorization", "Basic " + base64.b64encode(f"{user}:{pw}".encode()).decode())
    with urllib.request.urlopen(req, timeout=15) as r:
        s = json.load(r)
    top = Counter()
    for item in s.get("top_blocked_domains", []):
        for d, n in item.items():
            top[d] += n
    return {"queries": s.get("num_dns_queries", 0),
            "blocked": s.get("num_blocked_filtering", 0), "domains": top}


def from_portmaster(url, history=False):
    """Blocked connections per domain and app from Portmaster's netquery API.

    Portmaster listens on 127.0.0.1:817. Its query endpoint needs an API key:
    Settings > Developer > API Keys, add `<key>?read=user&write=user`, then
    export PORTMASTER_API_KEY=<key>.
    """
    key = os.environ.get("PORTMASTER_API_KEY")
    if not key:
        raise RuntimeError("set PORTMASTER_API_KEY (Portmaster: Settings > API Keys, "
                           "`<key>?read=user&write=user`)")
    body = {
        "select": ["domain", "profile_name", {"$count": {"field": "*", "as": "count"}}],
        "query": {"allowed": {"$eq": False}},
        "groupBy": ["domain", "profile_name"],
        "orderBy": [{"field": "count", "desc": True}],
        "pageSize": 5000,
        "databases": ["main", "history"] if history else ["main"],
    }
    req = urllib.request.Request(url.rstrip("/") + "/api/v1/netquery/query",
                                 data=json.dumps(body).encode(), method="POST",
                                 headers={"Authorization": f"Bearer {key}",
                                          "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=20) as r:
        rows = json.load(r).get("results") or []
    domains, apps = Counter(), Counter()
    for row in rows:
        n = int(row.get("count") or 0)
        d = (row.get("domain") or "").rstrip(".").lower()
        if d:
            domains[d] += n
        apps[row.get("profile_name") or "unknown"] += n
    blocked = sum(apps.values())
    return {"queries": None, "blocked": blocked, "domains": domains, "apps": apps}


QUESTION_RE = re.compile(r"\b[A-Z]{1,6} \(([a-z0-9_.-]+?)\.?\)")


def from_blocky(path):
    p = Path(path)
    files = sorted(p.glob("*")) if p.is_dir() else [p]
    queries, domains = 0, Counter()
    for f in files:
        if not f.is_file():
            continue
        for line in f.read_text(errors="replace").splitlines():
            queries += 1
            if "BLOCKED" not in line:
                continue
            m = QUESTION_RE.search(line)
            if m:
                domains[m.group(1).lower()] += 1
    return {"queries": queries, "blocked": sum(domains.values()), "domains": domains}


def render_terminal(rep):
    print(f"\nDATA EXPOSURE  (generated {rep['generated']})")
    print("─" * 60)
    for src in rep["sources"]:
        print(f"  {src}")
    print("\nBlocked, by category")
    for cat, n in rep["by_category"]:
        print(f"  {cat:42} {n:>10,}")
    if rep["top_owners"]:
        print("\nWho was trying to collect data")
        for owner, n in rep["top_owners"][:12]:
            print(f"  {owner:42} {n:>10,}")
    if rep["top_apps"]:
        print("\nApplications that tried (Portmaster)")
        for app, n in rep["top_apps"][:12]:
            print(f"  {app:42} {n:>10,}")
    if rep["top_domains"]:
        print("\nTop blocked domains (DNS)")
        for d, n, cat in rep["top_domains"][:15]:
            print(f"  {d:42} {n:>8,}  {cat}")
    print()


def render_html(rep, out):
    def rows(items, cols):
        return "".join("<tr>" + "".join(
            f'<td class="{"n" if isinstance(v, int) else ""}">'
            f'{f"{v:,}" if isinstance(v, int) else html.escape(str(v))}</td>' for v in it[:cols])
            + "</tr>" for it in items)
    total = sum(n for _, n in rep["by_category"])
    tiles = "".join(f'<div class="tile"><div class="k">{html.escape(c)}</div>'
                    f'<div class="v">{n:,}</div></div>' for c, n in rep["by_category"][:8])
    page = f"""<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Data Exposure</title>
<style>
:root{{--bg:#fafafa;--fg:#1c1e26;--muted:#666;--card:#fff;--line:#e4e4e8;--accent:#e63946}}
@media (prefers-color-scheme:dark){{:root{{--bg:#16171d;--fg:#e8e8ec;--muted:#9a9aa6;--card:#1f2029;--line:#2e2f3a}}}}
body{{margin:0;background:var(--bg);color:var(--fg);font:15px/1.5 system-ui,sans-serif}}
main{{max-width:960px;margin:0 auto;padding:24px 16px}}
h1{{margin:0 0 4px}} .sub{{color:var(--muted);margin:0 0 20px}}
.tiles{{display:grid;grid-template-columns:repeat(auto-fill,minmax(180px,1fr));gap:12px;margin-bottom:24px}}
.tile{{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:12px 14px}}
.tile .k{{color:var(--muted);font-size:13px}} .tile .v{{font-size:26px;font-weight:650;font-variant-numeric:tabular-nums}}
.total .v{{color:var(--accent)}}
section{{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:14px 16px;margin-bottom:16px;overflow-x:auto}}
table{{width:100%;border-collapse:collapse}} td{{padding:5px 8px;border-top:1px solid var(--line)}}
td.n{{text-align:right;font-variant-numeric:tabular-nums}} h2{{font-size:16px;margin:0 0 8px}}
ul{{margin:0;padding-left:18px;color:var(--muted)}}
</style></head><body><main>
<h1>Data exposure</h1>
<p class="sub">Requests that never left your devices. Generated {html.escape(rep['generated'])}.</p>
<div class="tiles"><div class="tile total"><div class="k">Total blocked</div><div class="v">{total:,}</div></div>{tiles}</div>
<section><h2>Blocked, by category</h2><table>{rows(rep['by_category'], 2)}</table></section>
<section><h2>Who was trying to collect data</h2><table>{rows(rep['top_owners'][:20], 2)}</table></section>
{f'<section><h2>Applications that tried (Portmaster)</h2><table>{rows(rep["top_apps"][:30], 2)}</table></section>' if rep["top_apps"] else ''}
<section><h2>Top blocked domains (DNS)</h2><table>{rows(rep['top_domains'][:40], 3)}</table></section>
<section><h2>Sources</h2><ul>{''.join(f'<li>{html.escape(s)}</li>' for s in rep['sources'])}</ul></section>
</main></body></html>
"""
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(page)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--extension", action="append", default=[])
    ap.add_argument("--adguard")
    ap.add_argument("--blocky-log")
    ap.add_argument("--portmaster", nargs="?", const="http://127.0.0.1:817")
    ap.add_argument("--portmaster-history", action="store_true",
                    help="also read Portmaster's history database (if history is enabled)")
    ap.add_argument("--out", default=str(ROOT / "dist" / "dashboard.html"))
    a = ap.parse_args()
    if not (a.extension or a.adguard or a.blocky_log or a.portmaster):
        ap.error("give at least one of --extension, --adguard, --blocky-log, --portmaster")

    db = load_db()
    by_cat, owners, domains, apps = Counter(), Counter(), Counter(), Counter()
    sources = []

    for f in a.extension:
        x = from_extension(f)
        for k, n in x["totals"].items():
            by_cat[k] += n
        sources.append(f"Extension ({x['browser']} {x['version']}), since {x.get('since') or 'install'}: "
                       f"{sum(x['totals'].values()):,} events")

    dns = []
    if a.adguard:
        try:
            dns.append(("AdGuard Home " + a.adguard, from_adguard(a.adguard)))
        except Exception as e:
            print(f"! AdGuard Home: {e}", file=sys.stderr)
    if a.blocky_log:
        dns.append(("blocky log " + a.blocky_log, from_blocky(a.blocky_log)))
    if a.portmaster:
        try:
            dns.append(("Portmaster " + a.portmaster, from_portmaster(a.portmaster, a.portmaster_history)))
        except Exception as e:
            print(f"! Portmaster: {e}", file=sys.stderr)

    for name, r in dns:
        listed = sum(r["domains"].values())
        total = f" of {r['queries']:,} queries" if r["queries"] is not None else " connections"
        apps.update(r.get("apps", {}))
        sources.append(f"{name}: {r['blocked']:,}{total} blocked"
                       + (" (not every block has a domain listed)" if listed < r["blocked"] else ""))
        for d, n in r["domains"].items():
            cat, owner = classify(d, db)
            by_cat[cat] += n
            domains[d] += n
            if owner:
                owners[owner] += n
        if listed < r["blocked"]:
            by_cat["not itemised (IP-only or beyond the top-domains list)"] += r["blocked"] - listed

    cat_of = {d: classify(d, db)[0] for d in domains}
    rep = {
        "generated": datetime.now().strftime("%Y-%m-%d %H:%M"),
        "sources": sources,
        "by_category": by_cat.most_common(),
        "top_owners": owners.most_common(),
        "top_domains": [(d, n, cat_of[d]) for d, n in domains.most_common()],
        "top_apps": apps.most_common(),
    }
    render_terminal(rep)
    render_html(rep, Path(a.out))
    print(f"HTML report: {a.out}")


if __name__ == "__main__":
    main()
