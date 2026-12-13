# SPDX-License-Identifier: GPL-3.0-or-later
"""Load and validate TrackerDB (trackerdb/**/*.toml)."""
import json
import re
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DB = ROOT / "trackerdb"

DOMAIN_RE = re.compile(r"^(?=.{1,253}$)([a-z0-9-]{1,63}\.)+[a-z]{2,63}$")
REQUIRED = ("domain", "owner", "purpose", "severity", "products", "added")
SEVERITIES = ("high", "medium", "low")
LEVELS = ("light", "moderate", "max")
DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")


def load():
    entries, seen = [], {}
    for path in sorted(DB.rglob("*.toml")):
        doc = tomllib.loads(path.read_text())
        rel = path.relative_to(DB).as_posix()
        for i, e in enumerate(doc.get("entry", []), 1):
            where = f"trackerdb/{rel} entry {i}"
            for k in REQUIRED:
                if not e.get(k):
                    raise SystemExit(f"{where}: missing '{k}'")
            if not DOMAIN_RE.match(e["domain"]):
                raise SystemExit(f"{where}: bad domain {e['domain']!r}")
            if e["severity"] not in SEVERITIES:
                raise SystemExit(f"{where}: severity must be one of {SEVERITIES}")
            if doc.get("opt_in") and e.get("level") not in LEVELS:
                raise SystemExit(f"{where}: opt-in entries need level in {LEVELS}")
            for k in ("added", "verified"):
                if e.get(k) and not DATE_RE.match(e[k]):
                    raise SystemExit(f"{where}: {k} must be YYYY-MM-DD")
            if e.get("verified") and not e.get("verified_by"):
                raise SystemExit(f"{where}: verified needs verified_by (maintainer handle)")
            if e["domain"] in seen:
                raise SystemExit(f"{where}: duplicate of {seen[e['domain']]}")
            seen[e["domain"]] = where
            e["category"] = doc["category"]
            e["opt_in"] = bool(doc.get("opt_in"))
            e["file"] = rel
            # telemetry/<vendor>.toml -> subcategory "microsoft", ...
            e["sub"] = path.stem if path.parent != DB else None
            e.setdefault("references", [])
            entries.append(e)
    return entries


def evidence():
    p = DB / "evidence.json"
    return json.loads(p.read_text()) if p.exists() else {"checked": None, "domains": {}}


def verified(e, ev):
    return bool(e["references"] or ev["domains"].get(e["domain"], {}).get("listed"))
