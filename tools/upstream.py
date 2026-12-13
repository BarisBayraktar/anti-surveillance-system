#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Find TrackerDB entries that Portmaster's and AdGuard's lists miss, and draft
upstream reports. Nothing is submitted: you read the drafts and file them.

    python3 tools/upstream.py            # download (cached 24h) and write the report
    python3 tools/upstream.py --offline  # cache only

Targets
  Portmaster  every tracker-category source in safing/intel-data lists/sources.yml
              (its own ads/analytics/telemetry lists plus the community lists it imports)
  AdGuard     AdGuard DNS filter + AdGuard Tracking Protection filter

Output: dist/upstream/report.md (gitignored with the rest of dist/upstream).
Only non-opt-in, corroborated entries are proposed. Opt-in policy blocks
(anti-cheat, DRM) are never sent upstream.
"""
import re
import sys
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from trackerdb import ROOT, evidence, load, verified  # noqa: E402
from verify import fetch, parse  # noqa: E402

PM_SOURCES = "https://raw.githubusercontent.com/safing/intel-data/master/lists/sources.yml"
PM_TRACKER_CATS = {"TRAC", "ADS", "ALYTC", "TELEM", "TRACO", "BAD"}
ADGUARD = {
    "AdGuard DNS filter": "https://adguardteam.github.io/AdGuardSDNSFilter/Filters/filter.txt",
    "AdGuard Tracking Protection": "https://filters.adtidy.org/extension/ublock/filters/3.txt",
}
OUT = ROOT / "dist" / "upstream" / "report.md"


def portmaster_urls(offline):
    text = fetch("Portmaster sources.yml", PM_SOURCES, offline)
    urls = []
    for block in text.split("\n  - name:"):
        cats = set(re.findall(r'category:\s*"?([A-Z]+)', block))
        url = re.search(r'url:\s*"?([^"\s]+)', block)
        fmt = re.search(r'format:\s*"?([a-z]+)', block)
        if url and cats & PM_TRACKER_CATS and (not fmt or fmt.group(1) in ("hosts", "domains", "dnsmasq")):
            urls.append(url.group(1))
    return urls


def coverage(domain, sets):
    """'full' (domain or a parent listed), 'partial' (only subdomains listed), or 'none'."""
    parents = {".".join(domain.split(".")[i:]) for i in range(len(domain.split(".")) - 1)}
    if any(parents & s for s in sets):
        return "full"
    suffix = "." + domain
    if any(any(x.endswith(suffix) for x in s) for s in sets):
        return "partial"
    return "none"


def table(rows):
    out = ["| Domain | Owner | Category | Purpose | Corroborated by |", "|---|---|---|---|---|"]
    for e, ev in rows:
        cat = e["category"] + (f"/{e['sub']}" if e.get("sub") else "")
        out.append(f"| `{e['domain']}` | {e['owner']} | {cat} | {e['purpose']} | "
                   f"{', '.join(ev.get('listed', [])) or '-'} |")
    return "\n".join(out)


def draft(target, rows):
    lines = [f"Suggested additions for {target}", "",
             "These endpoints are tracking/telemetry hosts. Each one is already listed by at "
             "least one independent community list (shown below); none is a general-purpose "
             "service, so blocking them should not break the products' main functions.", ""]
    for e, ev in rows:
        lines.append(f"- `{e['domain']}` ({e['owner']}): {e['purpose']}. "
                     f"Also listed in: {', '.join(ev.get('listed', []))}."
                     + (f" Note: {e['note']}" if e.get("note") else ""))
    lines += ["", "Source: Anti-Surveillance System TrackerDB "
              "(https://codefloe.com/BarisBayraktar/anti-surveillance-system)."]
    return "\n".join(lines)


def main():
    offline = "--offline" in sys.argv
    ev = evidence()
    candidates = [e for e in load() if not e["opt_in"] and verified(e, ev)]

    pm_sets, pm_names = [], []
    for i, url in enumerate(portmaster_urls(offline)):
        s = parse(fetch(f"PM source {i}", url, offline))
        if s:
            pm_sets.append(s)
            pm_names.append(url)
    ag_sets = [parse(fetch(n, u, offline)) for n, u in ADGUARD.items()]
    print(f"Portmaster: {len(pm_sets)} tracker lists, {sum(map(len, pm_sets)):,} entries; "
          f"AdGuard: {sum(map(len, ag_sets)):,} entries")

    results = {}
    for target, sets in (("Portmaster (safing/intel-data)", pm_sets),
                         ("AdGuard (DNS filter + Tracking Protection)", ag_sets)):
        cov = {e["domain"]: coverage(e["domain"], sets) for e in candidates}
        results[target] = ([e for e in candidates if cov[e["domain"]] == "none"],
                           [e for e in candidates if cov[e["domain"]] == "partial"])
    where = {
        "Portmaster (safing/intel-data)":
            "Open an issue or pull request at https://github.com/safing/intel-data "
            "(add to `lists/telemetry.txt`, `lists/analytics.txt`, `lists/ads.txt` or `lists/tracking-other.txt`). "
            "Note: intel-data is CC BY-SA 4.0.",
        "AdGuard (DNS filter + Tracking Protection)":
            "Report at https://github.com/AdguardTeam/AdguardFilters/issues "
            "or through https://reports.adguard.com.",
    }

    md = [f"# Upstream report ({date.today()})", "",
          f"{len(candidates)} corroborated, non-opt-in TrackerDB entries compared. "
          "Entries already covered by a parent domain count as covered.", "",
          "Nothing here has been submitted. Review each row before filing.", "",
          "**Limits of this comparison:** only whole-domain rules count. A list that blocks a "
          "path (for example `||googletagmanager.com/gtm.js`) or uses cosmetic rules shows the "
          "domain as missing here. List maintainers also leave some domains out on purpose to "
          "avoid breaking sites (Google Tag Manager is a common example). Check the list's own "
          "issue tracker for earlier decisions before filing.", ""]
    for target, (none, partial) in results.items():
        rows = [(e, ev["domains"].get(e["domain"], {})) for e in none]
        prow = [(e, ev["domains"].get(e["domain"], {})) for e in partial]
        md += [f"## {target}: {len(rows)} missing, {len(prow)} only partly covered", "", where[target], ""]
        if target.startswith("Portmaster"):
            md += ["Portmaster also has opt-in **big-tech** lists (Microsoft, Google, Meta, Apple, Amazon) "
                   "that may already block some of these when enabled; they are not counted here because "
                   "they're off by default.", ""]
        if rows:
            md += ["### Not covered", "", table(rows), "", "<details><summary>Draft report text</summary>",
                   "", "```", draft(target.split(" (")[0], rows), "```", "", "</details>", ""]
        if prow:
            md += ["### Only some subdomains covered", "",
                   "The list blocks specific subdomains, not the whole domain. Usually fine; "
                   "propose the parent only if other subdomains are clearly tracking too.", "",
                   table(prow), ""]
        print(f"{target}: {len(rows)} missing, {len(prow)} partial")
    md += ["## Lists compared", "", *[f"- {u}" for u in pm_names], *[f"- {u}" for u in ADGUARD.values()]]
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(md) + "\n")
    print(f"report: {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
