#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Install guard for macOS. launchd runs this whenever ~/Downloads or
# /Applications changes (see install.sh). For each new .app/.pkg/.dmg it reads
# the code-signing authority. If that matches a vendor in alternatives.json,
# or the name does, it shows the warning plus alternatives. "Move to Trash"
# trashes it through Finder, so it can still be recovered from the Trash.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
CATALOG="$HERE/alternatives.json"
SEEN="$HERE/seen.txt"
LOG="$HERE/guard.log"
touch "$SEEN"

sleep 3   # let downloads/copies finish

signer_of() {
  case "$1" in
    *.pkg) pkgutil --check-signature "$1" 2>/dev/null | sed -n 's/^ *1\. //p' | head -1 ;;
    *)     codesign -dv --verbose=2 "$1" 2>&1 | sed -n 's/^Authority=//p' | head -1 ;;
  esac
}

# Prints "vendor name<TAB>dialog text" when the item matches, nothing otherwise.
match() {
  /usr/bin/python3 - "$CATALOG" "$1" "$2" <<'PY'
import json, re, sys, os
cat = json.load(open(sys.argv[1])); path, signer = sys.argv[2], sys.argv[3]
name = os.path.splitext(os.path.basename(path))[0]
for v in cat["vendors"]:
    hit = signer and re.search(v["signer"], signer)
    hit = hit or any(re.search(r"(?i)(^|[^a-z])" + re.escape(a), name) for a in v["apps"])
    if not hit:
        continue
    g = cat["guard"]
    msg = g["forceful_message"] if g["style"] == "forceful" else g["factual_message"]
    lines = [msg, "", f"{os.path.basename(path)} ({v['name']})", ""]
    lines += [f"⚠ {g['flags'][f]}" for f in v.get("flags", [])]
    lines += ["", "Alternatives:"]
    cats = {c["id"]: c for c in cat["categories"]}
    for cid in v["categories"]:
        c = cats[cid]
        lines.append(f"{c['name']}:")
        # A vendor's "suggest" list picks the alternatives shown first.
        sug = v.get("suggest", [])
        alts = sorted(c["alternatives"], key=lambda a: (sug.index(a["name"]) if a["name"] in sug else len(sug)))
        lines += [f"   {a['name']}  {a['license']} ({a['class']})" for a in alts[:3]]
    print(g["title"] + "\t" + v["name"] + "\t" + "\n".join(lines))
    break
PY
}

shopt -s nullglob
for item in "$HOME/Downloads"/*.{dmg,pkg,app} /Applications/*.app; do
  # only items added/changed in the last 10 minutes
  [ -n "$(find "$item" -maxdepth 0 -mmin -10 2>/dev/null)" ] || continue
  grep -qxF "$item" "$SEEN" && continue
  echo "$item" >> "$SEEN"

  res=$(match "$item" "$(signer_of "$item")")
  [ -n "$res" ] || continue
  IFS=$'\t' read -r title vendor _ <<< "$res"
  text=${res#*$'\t'*$'\t'}

  # Text, title and path go in as arguments, never into the script source:
  # a file name can contain quotes (e.g. from an archive) and would otherwise
  # become AppleScript code.
  answer=$(osascript - "$text" "$title" 2>/dev/null <<'AS'
on run argv
  set msg to item 1 of argv
  set ttl to item 2 of argv
  button returned of (display dialog msg with title ttl with icon caution buttons {"Install anyway", "Move to Trash"} default button "Move to Trash")
end run
AS
)
  if [ "$answer" = "Move to Trash" ]; then
    osascript - "$item" >/dev/null <<'AS'
on run argv
  set f to (POSIX file (item 1 of argv)) as alias
  tell application "Finder" to delete f
end run
AS
    echo "$(date -u +%FT%TZ) trashed  $vendor  $item" >> "$LOG"
  else
    echo "$(date -u +%FT%TZ) allowed  $vendor  $item" >> "$LOG"
  fi
done
