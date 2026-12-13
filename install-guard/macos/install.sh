#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Install (or --uninstall) the macOS install guard as a per-user LaunchAgent.
set -euo pipefail
LABEL=org.antisurveillance.installguard
DEST="$HOME/Library/Application Support/AntiSurveillance/install-guard"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
HERE="$(cd "$(dirname "$0")" && pwd)"

if [ "${1:-}" = "--uninstall" ]; then
  launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
  rm -f "$PLIST"; rm -rf "$DEST"
  echo "Install guard removed."; exit 0
fi

mkdir -p "$DEST" "$HOME/Library/LaunchAgents"
cp "$HERE/guard.sh" "$DEST/"; chmod +x "$DEST/guard.sh"
cp "$HERE/../../catalog/alternatives.json" "$DEST/"

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>$DEST/guard.sh</string></array>
  <key>WatchPaths</key><array>
    <string>$HOME/Downloads</string>
    <string>/Applications</string>
  </array>
  <key>ThrottleInterval</key><integer>5</integer>
</dict></plist>
EOF
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
echo "Install guard active. macOS may ask once to let Terminal/osascript control Finder."
