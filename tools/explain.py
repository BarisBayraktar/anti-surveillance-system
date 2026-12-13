#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Explain why a domain is blocked.

    python3 tools/explain.py ads.example.doubleclick.net
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    q = sys.argv[1].lower().strip().rstrip(".")
    db = json.loads((ROOT / "dist" / "trackerdb.json").read_text())
    hits = [e for e in db["entries"] if q == e["domain"] or q.endswith("." + e["domain"])]
    if not hits:
        print(f"{q}: not in TrackerDB, so this project does not block it.")
        return
    lists_dir = ROOT / "dist" / "lists"
    for e in hits:
        ev = e.get("evidence", {})
        in_lists = sorted(p.name.removesuffix(".domains.txt") for p in lists_dir.glob("*.domains.txt")
                          if e["domain"] in p.read_text().split())
        print(f"""
{q}{'' if q == e['domain'] else f'  (matched rule: {e["domain"]})'}

  Owner:       {e['owner']}
  Category:    {e['category']}{'/' + e['sub'] if e.get('sub') else ''}{'  [opt-in policy]' if e['opt_in'] else ''}
  Purpose:     {e['purpose']}
  Severity:    {e['severity']}
  Products:    {', '.join(e['products'])}
  Corroborated by: {', '.join(ev.get('listed', [])) or 'none'}{'  (partial: ' + ', '.join(ev['partial']) + ')' if ev.get('partial') else ''}
  References:  {', '.join(e['references']) or '-'}
  If blocked:  {e.get('note') or 'nothing known to break'}
  In lists:    {', '.join(in_lists)}
  Reviewed:    {e.get('verified', 'not yet') + (' by ' + e['verified_by'] if e.get('verified_by') else '')}
  Defined in:  trackerdb/{e['source_file']}
  Evidence checked: {db['evidence_checked'] or 'never'}""")


if __name__ == "__main__":
    main()
