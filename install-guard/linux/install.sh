#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Install (or --uninstall) the GNU/Linux install guard. Run as root:
#   sudo ./install.sh            sudo ./install.sh --uninstall
# Sets up whatever applies: pacman hook, APT hook, Flatpak wrapper.
set -eu
LIB=/usr/local/lib/ass-install-guard
BIN=/usr/local/bin/ass-install-guard
PACMAN_HOOK=/etc/pacman.d/hooks/90-ass-install-guard.hook
APT_CONF=/etc/apt/apt.conf.d/90ass-install-guard
FLATPAK_WRAP=/usr/local/bin/flatpak
HERE=$(cd "$(dirname "$0")" && pwd)

[ "$(id -u)" = 0 ] || { echo "run as root (sudo)"; exit 1; }

if [ "${1:-}" = "--uninstall" ]; then
  rm -f "$PACMAN_HOOK" "$APT_CONF" "$BIN"
  grep -q ass-install-guard "$FLATPAK_WRAP" 2>/dev/null && rm -f "$FLATPAK_WRAP"
  rm -rf "$LIB"
  echo "Install guard removed."
  exit 0
fi

command -v python3 >/dev/null || { echo "python3 is required"; exit 1; }
mkdir -p "$LIB"
install -m 0755 "$HERE/ass-install-guard" "$LIB/ass-install-guard"
install -m 0644 "$HERE/../../catalog/alternatives.json" "$LIB/alternatives.json"
ln -sf "$LIB/ass-install-guard" "$BIN"
echo "installed  $BIN"

if command -v pacman >/dev/null; then
  mkdir -p /etc/pacman.d/hooks
  cat > "$PACMAN_HOOK" <<'EOF'
# Anti-Surveillance install guard: asks before installing listed packages.
# New installs only; upgrades are never interrupted.
[Trigger]
Operation = Install
Type = Package
Target = *

[Action]
Description = Checking packages against the install guard...
When = PreTransaction
Exec = /usr/local/bin/ass-install-guard --pacman
NeedsTargets
AbortOnFail
EOF
  echo "installed  $PACMAN_HOOK"
fi

if command -v apt-get >/dev/null; then
  cat > "$APT_CONF" <<'EOF'
// Anti-Surveillance install guard: asks before installing listed packages.
// Already-installed packages (upgrades) are skipped by the guard itself.
DPkg::Pre-Install-Pkgs { "/usr/local/bin/ass-install-guard --apt"; };
EOF
  echo "installed  $APT_CONF"
fi

if [ -x /usr/bin/flatpak ]; then
  if [ -e "$FLATPAK_WRAP" ] && ! grep -q ass-install-guard "$FLATPAK_WRAP"; then
    echo "skipped    $FLATPAK_WRAP exists and is not ours"
  else
    install -m 0755 "$HERE/flatpak-wrapper" "$FLATPAK_WRAP"
    echo "installed  $FLATPAK_WRAP (covers 'flatpak install' in a terminal)"
  fi
fi

echo
echo "Not covered: dnf/zypper (use 'ass-install-guard --check NAME' by hand),"
echo "and graphical stores (GNOME Software, Discover), which bypass these hooks."
