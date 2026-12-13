# Roadmap

**Goal:** make surveillance less valuable by denying it reliable data. The
project doesn't attack ad infrastructure, and its own code never generates ad
clicks.

## Done

- [x] TrackerDB: categorised, evidence-checked entries; `tools/explain.py`
- [x] Lists for Portmaster, AdGuard (Home), Blokada, Pi-hole, NextDNS, RethinkDNS, hosts, dnsmasq, Unbound
- [x] Browser extension (MV3, Firefox + Chromium): per-category blocking, ping blocking, link-decoration stripping, per-tab blocked counts
- [x] Browser policies: uBO / Chameleon / AdNauseam (opt-in), DRM off, Total Cookie Protection, GPC
- [x] OS packs: Windows (own script + WinUtil presets), macOS, Android (+ Orbot), iOS
- [x] Kernel anti-cheat monitor: report privilege/network, optional firewall or disable, restore
- [x] Factual install guard with vendor characteristics and license-classed alternatives
- [x] Data-broker removal guide (links BADBOOL, DROP, GDPR tools)
- [x] Browser: WebRTC IP-leak protection, bounce-tracking redirect unwrapping (`trackerdb/redirectors.toml`), CNAME-cloaked tracker blocking (Firefox `dns` API)
- [x] Fingerprinting: normalize, don't randomize. Firefox fingerprinting protection by default, Chameleon opt-in
- [x] TrackerDB: smart-TV (LG, Roku, Vizio/Inscape, Samba TV), OEMs (Huawei, Oppo/Realme, Vivo), game & GPU telemetry, maintainer `verified` dates
- [x] Dashboard: `tools/dashboard.py` combines extension exports, AdGuard Home stats and blocky logs by TrackerDB category
- [x] Integrations: AdGuard Home and blocky setups, Portmaster / RethinkDNS / LuLu guides

## Next

- [ ] Portmaster in the dashboard (needs its local query API documented and tested)
- [ ] Install warning on GNU/Linux (hook for Flatpak / package-manager installs)
- [ ] Maintainer review pass: set `verified` / `verified_by` on TrackerDB entries
- [ ] Submit corroborated endpoints that Portmaster's and AdGuard's lists miss upstream

## Larger pieces: build on existing GPL projects instead of rewriting them

| Need | Build on | Status |
|---|---|---|
| Per-app system firewall + "which app contacted what" | **Portmaster** (GPL-3.0; Windows + GNU/Linux) | list import guide: `integrations/portmaster/` |
| Local encrypted DNS resolver with CNAME uncloaking | **AdGuard Home** (GPL-3.0) or **blocky** (Apache-2.0) | ready-to-run setups: `integrations/adguard-home/`, `integrations/blocky/` |
| Android system-wide filtering without root | **RethinkDNS** (Apache-2.0) | setup guide incl. Orbot chaining: `integrations/rethinkdns/` |
| macOS per-app firewall | **LuLu** (GPL-3.0) | setup guide: `integrations/lulu/` |

## Platform capabilities (don't promise more than this)

| | Windows | macOS | GNU/Linux | Android | iOS |
|---|---|---|---|---|---|
| DNS filtering | yes | yes | yes | yes (Private DNS / local VPN) | yes (DNS profile) |
| Per-app firewall | yes (WFP) | yes (Network Extension) | yes (nftables/eBPF) | yes, no root (local VPN) | **no** |
| OS telemetry settings | yes | partly | n/a (distro) | partly (ADB) | **manual only** |
| Install warning | yes | yes | not yet | no | no |
| Kernel anti-cheat control | yes | n/a | n/a | n/a | n/a |
