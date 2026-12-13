#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Android telemetry reduction over ADB. No root needed.
#
#   ./harden.sh                      private DNS + disable known telemetry apps
#   ./harden.sh --dns <hostname>     use another DoT resolver (default AdGuard DNS)
#   ./harden.sh --undo               re-enable the apps, restore automatic DNS
#   ./harden.sh --orbot [--orbot-apk Orbot.apk]
#                                    also set up Orbot (Tor) as an always-on,
#                                    leak-blocking VPN for all apps
#
# Orbot: get it from F-Droid (Guardian Project repo), Google Play, or the
# signed APK at https://github.com/guardianproject/orbot-android/releases.
# --orbot-apk installs an APK you downloaded yourself.
#
# Apps are DISABLED for user 0 (pm disable-user), not uninstalled, so the
# change survives reboots and is fully reversible. Only packages that are
# safe to disable are listed. Missing packages are skipped.
#
# Prereqs: Developer options > USB debugging on, `adb devices` shows the phone.
set -euo pipefail

DNS=dns.adguard-dns.com
UNDO=0 ORBOT=0 ORBOT_APK=""
ORBOT_PKG=org.torproject.android
while [ $# -gt 0 ]; do
  case "$1" in
    --dns) DNS="$2"; shift ;;
    --undo) UNDO=1 ;;
    --orbot) ORBOT=1 ;;
    --orbot-apk) ORBOT=1; ORBOT_APK="$2"; shift ;;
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
INSTALLED=$(adb shell pm list packages | sed 's/^package://' | tr -d '\r')

for p in "${PKGS[@]}"; do
  grep -qx "$p" <<< "$INSTALLED" || continue
  if [ "$UNDO" = 1 ]; then
    adb shell pm enable --user 0 "$p" && echo "enabled  $p"
  else
    adb shell pm disable-user --user 0 "$p" && echo "disabled $p"
  fi
done

if [ "$UNDO" = 1 ]; then
  adb shell settings put global private_dns_mode opportunistic
  adb shell settings delete global private_dns_specifier || true
  echo "Private DNS back to Automatic."
else
  adb shell settings put global private_dns_mode hostname
  adb shell settings put global private_dns_specifier "$DNS"
  echo "Private DNS set to $DNS (blocks ads/trackers system-wide)."
fi

if [ "$ORBOT" = 1 ] && [ "$UNDO" = 0 ]; then
  if [ -n "$ORBOT_APK" ]; then
    [ -f "$ORBOT_APK" ] || { echo "no such file: $ORBOT_APK"; exit 1; }
    adb install -r "$ORBOT_APK"
    INSTALLED=$(adb shell pm list packages | sed 's/^package://' | tr -d '\r')
  fi
  if ! grep -qx "$ORBOT_PKG" <<< "$INSTALLED"; then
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
EOF
