#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Android telemetry and bloat reduction over ADB. No root needed.
#
#   ./harden.sh --dry-run            show what would change, change nothing
#   ./harden.sh                      private DNS + disable known telemetry apps
#                                    + UAD "Recommended" preinstalled bloat
#   ./harden.sh --advanced           also UAD "Advanced" packages (may break features)
#   ./harden.sh --no-uad             only the small built-in telemetry list
#   ./harden.sh --keep a.b,c.d       never touch these packages
#   ./harden.sh --yes                don't ask before disabling UAD packages
#   ./harden.sh --dns <hostname>     use another DoT resolver (default AdGuard DNS)
#   ./harden.sh --undo               re-enable what this script disabled, restore DNS
#   ./harden.sh --orbot [--orbot-apk Orbot.apk]
#                                    also set up Orbot (Tor) as an always-on,
#                                    leak-blocking VPN for all apps
#
# Package list: uad-packages.tsv, from Universal Android Debloater (UAD-ng,
# GPL-3.0), refreshed with tools/uad.py. Only preinstalled (system) apps are
# disabled, never apps you installed; UAD's "Expert" and "Unsafe" tiers are
# never touched. Packages holding the phone's home screen, keyboard, browser,
# dialer or SMS role are skipped, so the phone stays usable.
#
# Apps are DISABLED for user 0 (pm disable-user), not uninstalled, so the
# change survives reboots and is fully reversible. Before changing anything the
# script saves what it disabled and the old DNS setting under
# ${XDG_STATE_HOME:-~/.local/state}/anti-surveillance/android/<serial>.*;
# --undo reads that back. A factory reset also restores everything.
#
# Orbot: get it from F-Droid (Guardian Project repo), Google Play, or the
# signed APK at https://github.com/guardianproject/orbot-android/releases.
# --orbot-apk installs an APK you downloaded yourself.
#
# Prereqs: Developer options > USB debugging on, `adb devices` shows the phone.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
UAD_LIST="$HERE/uad-packages.tsv"
DNS=dns.adguard-dns.com
UNDO=0 DRY=0 ORBOT=0 ORBOT_APK="" UAD=1 ADVANCED=0 YES=0 KEEP=""
ORBOT_PKG=org.torproject.android
while [ $# -gt 0 ]; do
  case "$1" in
    --dns) DNS="$2"; shift ;;
    --undo) UNDO=1 ;;
    --dry-run) DRY=1 ;;
    --advanced) ADVANCED=1 ;;
    --no-uad) UAD=0 ;;
    --keep) KEEP="$2"; shift ;;
    --yes|-y) YES=1 ;;
    --orbot) ORBOT=1 ;;
    --orbot-apk) ORBOT=1; ORBOT_APK="$2"; shift ;;
    -h|--help) sed -n '3,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

PKGS=(
  # Meta preinstalls (Samsung, OnePlus, Xiaomi...): background "app manager"
  com.facebook.appmanager
  com.facebook.services
  com.facebook.system
  # Xiaomi analytics + system ad service
  com.miui.analytics
  com.miui.msa.global
  com.xiaomi.joyose        # also does thermal/perf tuning on some models
  # Samsung customization/marketing services
  com.samsung.android.mobileservice.ps
  com.samsung.android.app.tips
  # Microsoft preinstalls on Samsung
  com.microsoft.appmanager
)

adb get-state >/dev/null 2>&1 || { echo "no device: check 'adb devices'"; exit 1; }
SERIAL=$(adb get-serialno | tr -d '\r' | tr -c 'A-Za-z0-9._\n-' '_')
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/anti-surveillance/android"
STATE="$STATE_DIR/$SERIAL.disabled"   # packages this script disabled
DNS_STATE="$STATE_DIR/$SERIAL.dns"     # private DNS before the first run

sh_adb() { adb shell "$@" | tr -d '\r'; }

# ---------------------------------------------------------------- undo
if [ "$UNDO" = 1 ]; then
  if [ -s "$STATE" ]; then
    mapfile -t BACK < <(sort -u "$STATE")
  else
    # no state file (older version of this script): the built-in list only
    BACK=("${PKGS[@]}")
  fi
  DISABLED=$(sh_adb pm list packages -d | sed 's/^package://')
  n=0
  for p in "${BACK[@]}"; do
    grep -qxF "$p" <<< "$DISABLED" || continue
    if [ "$DRY" = 1 ]; then echo "would enable $p"; n=$((n+1)); continue; fi
    adb shell pm enable --user 0 "$p" >/dev/null 2>&1 && { echo "enabled  $p"; n=$((n+1)); }
  done
  echo "$n package(s) $([ "$DRY" = 1 ] && echo "would be " )re-enabled."
  if [ "$DRY" = 1 ]; then
    echo "would restore Private DNS$([ -s "$DNS_STATE" ] && echo " from $DNS_STATE")"
    exit 0
  fi
  if [ -s "$DNS_STATE" ]; then
    { read -r mode; read -r spec; } < "$DNS_STATE"
    if [ "$mode" = null ] || [ -z "$mode" ]; then
      adb shell settings delete global private_dns_mode >/dev/null || true
    else
      adb shell settings put global private_dns_mode "$mode"
    fi
    if [ "$spec" = null ] || [ -z "$spec" ]; then
      adb shell settings delete global private_dns_specifier >/dev/null || true
    else
      adb shell settings put global private_dns_specifier "$spec"
    fi
    [ "$spec" = null ] && spec=""
    [ "$spec" = null ] && spec=""
    echo "Private DNS restored (${mode:-default}${spec:+ $spec})."
  else
    adb shell settings put global private_dns_mode opportunistic
    adb shell settings delete global private_dns_specifier >/dev/null || true
    echo "Private DNS back to Automatic."
  fi
  rm -f "$STATE" "$DNS_STATE"
  exit 0
fi

# ---------------------------------------------------------------- plan
ENABLED=$(sh_adb pm list packages -e | sed 's/^package://')
# UAD also lists store apps; only touch preinstalled (system) ones, never
# something the user installed on purpose.
SYSTEM=$(sh_adb pm list packages -s | sed 's/^package://')

# Packages the phone needs to stay usable: role holders and keyboards.
PROTECT=$(
  for role in HOME BROWSER DIALER SMS; do
    sh_adb cmd role get-role-holders "android.app.role.$role" 2>/dev/null | tr ';' '\n'
  done
  sh_adb cmd package resolve-activity --brief -a android.intent.action.MAIN \
    -c android.intent.category.HOME 2>/dev/null | tail -1 | cut -d/ -f1
  sh_adb settings get secure enabled_input_methods | tr ':' '\n' | cut -d/ -f1
  sh_adb settings get secure default_input_method | cut -d/ -f1
  tr ',' '\n' <<< "$KEEP"
)
PROTECT=$(grep -v '^$' <<< "$PROTECT" | sort -u || true)

TIERS="Recommended"
[ "$ADVANCED" = 1 ] && TIERS="Recommended|Advanced"
if [ "$UAD" = 1 ] && [ ! -f "$UAD_LIST" ]; then
  echo "missing $UAD_LIST (run tools/uad.py, or use --no-uad)" >&2; exit 1
fi

# Candidates as "package<TAB>why": the built-in list, then UAD's chosen tiers.
candidates() {
  for p in "${PKGS[@]}"; do printf '%s\tbuilt-in telemetry list\n' "$p"; done
  if [ "$UAD" = 1 ]; then
    awk -F'\t' -v t="^($TIERS)\$" '
      FILENAME == ARGV[1] { S[$1] = 1; next }
      !/^#/ && $3 ~ t && ($1 in S) { print $1 "\tUAD " $3 ", " $2 ": " $4 }' \
      <(printf '%s\n' "$SYSTEM") "$UAD_LIST"
  fi
}
# Arguments: enabled-list protected-list; candidates on stdin.
# Prints the plan, or with a third argument 1 the candidates that are protected.
filter() {
  awk -F'\t' -v keep="${3:-0}" '
    FILENAME == ARGV[1] { E[$1] = 1; next }
    FILENAME == ARGV[2] { P[$1] = 1; next }
    !($1 in E) || seen[$1]++ { next }
    keep == 1 { if ($1 in P) print $1; next }
    !($1 in P)' "$1" "$2" -
}
PLAN=$(candidates | filter <(printf '%s\n' "$ENABLED") <(printf '%s\n' "$PROTECT"))
SKIPPED=$(candidates | filter <(printf '%s\n' "$ENABLED") <(printf '%s\n' "$PROTECT") 1)
COUNT=$(grep -c . <<< "$PLAN" || true)

if [ "$DRY" = 1 ]; then
  [ -n "$PLAN" ] && awk -F'\t' '{ printf "would disable %-50s %s\n", $1, $2 }' <<< "$PLAN"
  [ -n "$SKIPPED" ] && sed 's/^/kept (in use or --keep) /' <<< "$SKIPPED"
  echo "$COUNT package(s) would be disabled."
  echo "would set Private DNS to $DNS (current: $(sh_adb settings get global private_dns_mode) $(sh_adb settings get global private_dns_specifier))"
  exit 0
fi

UADCOUNT=$(grep -c $'\tUAD ' <<< "$PLAN" || true)
if [ "$UADCOUNT" -gt 0 ] && [ "$YES" = 0 ]; then
  if [ -t 0 ]; then
    echo "$UADCOUNT UAD package(s) ($TIERS) are enabled on this phone and will be disabled."
    echo "See the list first with --dry-run. Keep some with --keep pkg,pkg."
    read -r -p "Disable them? [y/N] " a
    case "$a" in y|Y|yes) ;; *) PLAN=$(grep -v $'\tUAD ' <<< "$PLAN" || true)
                               echo "Skipping UAD packages." ;; esac
  else
    echo "Not a terminal: skipping $UADCOUNT UAD package(s). Re-run with --yes to disable them."
    PLAN=$(grep -v $'\tUAD ' <<< "$PLAN" || true)
  fi
fi

# ---------------------------------------------------------------- apply
mkdir -p "$STATE_DIR"
if [ ! -s "$DNS_STATE" ]; then
  { sh_adb settings get global private_dns_mode
    sh_adb settings get global private_dns_specifier; } > "$DNS_STATE"
fi

n=0
while IFS=$'\t' read -r p _; do
  [ -n "$p" ] || continue
  out=$(adb shell pm disable-user --user 0 "$p" 2>&1 || true)
  if [[ "$out" == *disabled-user* ]]; then
    echo "$p" >> "$STATE"     # record before moving on: undo stays exact
    echo "disabled $p"
    n=$((n+1))
  else
    echo "skipped  $p (the system refused)"
  fi
done <<< "$PLAN"
echo "$n package(s) disabled. Undo: $0 --undo"

adb shell settings put global private_dns_mode hostname
adb shell settings put global private_dns_specifier "$DNS"
echo "Private DNS set to $DNS (blocks ads/trackers system-wide)."

if [ "$ORBOT" = 1 ]; then
  if [ -n "$ORBOT_APK" ]; then
    [ -f "$ORBOT_APK" ] || { echo "no such file: $ORBOT_APK"; exit 1; }
    adb install -r "$ORBOT_APK"
  fi
  if ! sh_adb pm list packages | sed 's/^package://' | grep -qx "$ORBOT_PKG"; then
    echo "Orbot is not installed. Install it from F-Droid (Guardian Project repo),"
    echo "Google Play, or pass --orbot-apk with the APK from"
    echo "https://github.com/guardianproject/orbot-android/releases, then re-run."
    exit 1
  fi
  adb shell monkey -p "$ORBOT_PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1 || true
  cat <<'EOF'

Orbot is open on the phone. To make sure NOTHING leaks outside Tor:
  1. In Orbot: tap Connect and approve the VPN request. Under "Choose Apps"
     (or "Tor-enabled apps"), select all apps.
  2. On the phone, find VPN settings (opening now):
       Orbot > gear icon > "Always-on VPN"                 ON
                          > "Block connections without VPN" ON
     Now if Tor drops, traffic is blocked instead of going out in the clear.
  3. If sites fail to resolve while Orbot is on, set Private DNS to Off.
     Orbot resolves DNS through Tor itself.
Note: Android allows one VPN at a time, so Orbot replaces RethinkDNS/NetGuard.
To keep RethinkDNS's firewall + blocklists, leave Orbot in proxy mode and turn on
RethinkDNS > Configure > Proxy > Orbot instead.
EOF
  adb shell am start -a android.settings.VPN_SETTINGS >/dev/null 2>&1 || true
fi

cat <<'EOF'

By hand on the phone:
  Settings > Privacy > Ads                  > Delete advertising ID
  Settings > Google > Usage & diagnostics   > off
  Settings > Location > Location services   > Google Location Accuracy / Wi-Fi & Bluetooth scanning off
For per-app firewalling without root, use RethinkDNS or NetGuard (F-Droid)
and load dist/lists/bundle-mobile.domains.txt as a blocklist.
Watch for new tracking/bloat apps: install-guard/android/guard.py --watch
EOF
