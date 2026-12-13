#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maintainer review pass for TrackerDB.

    python3 tools/review.py --by <your-handle>          review unreviewed entries one by one
    python3 tools/review.py --by <handle> --category smart-tv
    python3 tools/review.py --report                     status table, no changes

For each entry it shows what TrackerDB says, which community lists
corroborate it, and whether the domain resolves right now. You decide:

    v  verified: you checked it (traffic capture, vendor docs, or a source you trust)
    s  skip      r  re-review entries already older than a year   q  quit

Choosing "v" writes `verified = "<today>"` and `verified_by = "<handle>"`
into the entry's TOML. Nothing is marked without your keypress: a review
is a human statement, not something this tool can decide.
"""
import argparse
import re
import socket
import sys
from datetime import date, timedelta
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from trackerdb import DB, evidence, load  # noqa: E402

STALE = timedelta(days=365)


def resolves(domain):
    """'yes', 'subdomains only', or 'no' (apex domains of trackers often have no A record)."""
    for host in (domain, "www." + domain):
        try:
            socket.getaddrinfo(host, None)
            return "yes" if host == domain else "subdomains only"
        except OSError:
            continue
    return "no"


def mark(entry, handle):
    path = DB / entry["file"]
    text = path.read_text()
    blocks = text.split("[[entry]]")
    for i, b in enumerate(blocks):
        if re.search(rf'^domain = "{re.escape(entry["domain"])}"$', b, re.M):
            b = re.sub(r'^verified(_by)? = .*\n', "", b, flags=re.M)
            b = re.sub(r'^(added = .*)$', rf'\1\nverified = "{date.today()}"\nverified_by = "{handle}"',
                       b, count=1, flags=re.M)
            blocks[i] = b
            path.write_text("[[entry]]".join(blocks))
            return True
    return False


def needs_review(e, rerun):
    if not e.get("verified"):
        return True
    return rerun and date.fromisoformat(e["verified"]) < date.today() - STALE


def report(entries, ev):
    by = {}
    for e in entries:
        k = e["category"] + (f"/{e['sub']}" if e.get("sub") else "")
        s = by.setdefault(k, [0, 0, 0])
        s[0] += 1
        if e.get("verified"):
            s[1] += 1
            if date.fromisoformat(e["verified"]) < date.today() - STALE:
                s[2] += 1
    print(f"{'category':28} {'entries':>8} {'reviewed':>9} {'stale':>6}")
    for k, (n, r, st) in sorted(by.items()):
        print(f"{k:28} {n:>8} {r:>9} {st:>6}")
    tot = [sum(x) for x in zip(*by.values())]
    print(f"{'total':28} {tot[0]:>8} {tot[1]:>9} {tot[2]:>6}")
    print(f"\nevidence.json checked: {ev['checked'] or 'never'}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--by", help="your maintainer handle (required to mark entries)")
    ap.add_argument("--category", help="only this category, e.g. smart-tv or telemetry")
    ap.add_argument("--report", action="store_true")
    a = ap.parse_args()
    entries, ev = load(), evidence()
    if a.report:
        report(entries, ev)
        return
    if not a.by or not re.fullmatch(r"[A-Za-z0-9_.-]{2,40}", a.by):
        ap.error("--by <handle> is required (letters, digits, . _ -)")
    if not sys.stdin.isatty():
        ap.error("review is interactive; run it in a terminal")

    rerun = False
    todo = [e for e in entries if not a.category or e["category"] == a.category]
    done = 0
    for e in todo:
        if not needs_review(e, rerun):
            continue
        evd = ev["domains"].get(e["domain"], {})
        print(f"""
── {e['domain']}  [{e['category']}{'/' + e['sub'] if e.get('sub') else ''}]{'  opt-in' if e['opt_in'] else ''}
   owner      {e['owner']}
   purpose    {e['purpose']}
   severity   {e['severity']}   products: {', '.join(e['products'])}
   lists      {', '.join(evd.get('listed', [])) or 'none'}{'  (partial: ' + ', '.join(evd['partial']) + ')' if evd.get('partial') else ''}
   refs       {', '.join(e['references']) or '-'}
   resolves   {resolves(e['domain'])}
   reviewed   {e.get('verified', 'never')}""")
        while True:
            c = input("   [v]erified  [s]kip  [r]e-review stale too  [q]uit > ").strip().lower()
            if c in ("v", "s", "q", "r"):
                break
        if c == "q":
            break
        if c == "r":
            rerun = True
            continue
        if c == "v" and mark(e, a.by):
            done += 1
            print(f"   ✓ marked verified by {a.by}")
    print(f"\n{done} entr{'y' if done == 1 else 'ies'} marked. Run: python3 tools/build.py --strict")


if __name__ == "__main__":
    main()
