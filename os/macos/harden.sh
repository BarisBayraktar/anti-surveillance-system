#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Reduce macOS analytics and advertising data collection.
#
#   ./harden.sh --dry-run   show what would change
#   ./harden.sh             apply (asks for sudo for system-wide settings)
#   ./harden.sh --hosts     also add the macos-telemetry hosts block
#   ./harden.sh --undo      restore saved values and remove the hosts block
#
# Software Update, App Store and iCloud keep working. Some settings, such as
# Siri and "Share iPhone & Watch Analytics", are only exposed in System
# Settings > Privacy & Security; the script prints those at the end.
set -euo pipefail

STATE="$HOME/Library/Application Support/AntiSurveillance"
BACKUP="$STATE/defaults-backup.tsv"
HOSTS=/etc/hosts
MARK='# >>> anti-surveillance-system'
MARK_END='# <<< anti-surveillance-system'
HERE="$(cd "$(dirname "$0")" && pwd)"
LIST="$HERE/../../dist/lists/macos-telemetry.hosts"
CRASH="/Library/Application Support/CrashReporter/DiagnosticMessagesHistory.plist"

DRY=0 UNDO=0 DOHOSTS=0
for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    --undo) UNDO=1 ;;
    --hosts) DOHOSTS=1 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done

# scope<TAB>domain<TAB>key<TAB>type<TAB>value   (scope: user | system)
SETTINGS=$(cat <<EOF
user	com.apple.AdLib	allowApplePersonalizedAdvertising	-bool	false
user	com.apple.AdLib	allowIdentifierForAdvertising	-bool	false
user	com.apple.AdLib	personalizedAdsMigrated	-bool	false
user	com.apple.assistant.support	Search Queries Data Sharing Status	-int	2
user	com.apple.lookup.shared	LookupSuggestionsDisabled	-bool	true
system	$CRASH	AutoSubmit	-bool	false
system	$CRASH	ThirdPartyDataSubmit	-bool	false
EOF
)

run() { if [ "$DRY" = 1 ]; then echo "would run: $*"; else "$@"; fi; }
as() { if [ "$1" = system ]; then shift; run sudo "$@"; else shift; run "$@"; fi; }

remove_hosts() {
  grep -qF "$MARK" "$HOSTS" || return 0
  run sudo sed -i '' "/^$MARK\$/,/^$MARK_END\$/d" "$HOSTS"
}

flush_dns() { run sudo dscacheutil -flushcache; run sudo killall -HUP mDNSResponder || true; }

if [ "$UNDO" = 1 ]; then
  [ -f "$BACKUP" ] || { echo "no backup at $BACKUP"; exit 1; }
  while IFS=$'\t' read -r scope dom key type old; do
    if [ "$old" = "__unset__" ]; then
      as "$scope" defaults delete "$dom" "$key" 2>/dev/null || true
    else
      as "$scope" defaults write "$dom" "$key" "$type" "$old"
    fi
  done < "$BACKUP"
  remove_hosts; flush_dns
  run rm -f "$BACKUP"
  echo "Restored. Log out and back in to finish."
  exit 0
fi

run mkdir -p "$STATE"
if [ -f "$BACKUP" ]; then
  echo "backup exists at $BACKUP; keeping the original"
  KEEP=1
else
  KEEP=0
  [ "$DRY" = 1 ] || : > "$BACKUP"
fi

while IFS=$'\t' read -r scope dom key type val; do
  if [ "$KEEP" = 0 ] && [ "$DRY" = 0 ]; then
    old=$(defaults read "$dom" "$key" 2>/dev/null || echo "__unset__")
    # defaults read prints booleans as 1/0
    if [ "$type" = "-bool" ] && [ "$old" != "__unset__" ]; then
      [ "$old" = 1 ] && old=true || old=false
    fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$scope" "$dom" "$key" "$type" "$old" >> "$BACKUP"
  fi
  as "$scope" defaults write "$dom" "$key" "$type" "$val"
done <<< "$SETTINGS"

if [ "$DOHOSTS" = 1 ]; then
  [ -f "$LIST" ] || { echo "missing $LIST; run: python3 tools/build.py"; exit 1; }
  remove_hosts
  if [ "$DRY" = 1 ]; then
    echo "would append $(grep -c '^0.0.0.0' "$LIST") entries to $HOSTS"
  else
    { echo; echo "$MARK"; grep '^0.0.0.0' "$LIST"; echo "$MARK_END"; } | sudo tee -a "$HOSTS" >/dev/null
  fi
  flush_dns
fi

cat <<'EOF'

Done. Also turn these off by hand (no supported command-line switch exists):
  System Settings > Privacy & Security > Analytics & Improvements   (all toggles)
  System Settings > Privacy & Security > Apple Advertising          (Personalized Ads)
  System Settings > Siri / Apple Intelligence                       (if unused)
  System Settings > Spotlight > "Help Apple improve Search"
Undo everything with: ./harden.sh --undo
EOF
