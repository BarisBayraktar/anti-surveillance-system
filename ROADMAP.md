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

## Next

- [ ] **Browser:** WebRTC IP-leak policy, bounce-tracking redirect stripping
  (`?url=` unwrapping), CNAME-cloaked tracker detection (Firefox `dns` API)
- [ ] **Fingerprinting:** normalize, don't randomize. Recommend Firefox
  `privacy.fingerprintingProtection` or Mullvad Browser over per-site random
  values, which make a browser *more* unique
- [ ] **TrackerDB:** smart-TV (LG, Roku, Vizio), more OEMs (Huawei, Oppo,
  Vivo), game telemetry, a per-entry `verified` date set by maintainers
- [ ] **Dashboard:** aggregate counts across the extension and the DNS
  resolver (AdGuard Home and Portmaster both expose query logs to read)

## Larger pieces: build on existing GPL projects instead of rewriting them

| Need | Build on | Why |
|---|---|---|
| Per-app system firewall + "which app contacted what" | **Portmaster** (GPL-3.0; Windows + Linux) | already does per-app rules over WFP / nfqueue. Ship TrackerDB as a Portmaster filter list and contribute upstream |
| Local encrypted DNS resolver with CNAME uncloaking | **AdGuard Home** (GPL-3.0) or **blocky** (Apache-2.0) | both support DoH/DoT upstreams, CNAME blocking and query logs |
| Android system-wide filtering without root | **RethinkDNS** (Apache-2.0) | local-VPN firewall + DNS, can chain to Orbot |
| macOS per-app firewall | **LuLu** (GPL-3.0) | Network Extension-based |

## Platform capabilities (don't promise more than this)

| | Windows | macOS | Linux | Android | iOS |
|---|---|---|---|---|---|
| DNS filtering | yes | yes | yes | yes (Private DNS / local VPN) | yes (DNS profile) |
| Per-app firewall | yes (WFP) | yes (Network Extension) | yes (nftables/eBPF) | yes, no root (local VPN) | **no** |
| OS telemetry settings | yes | partly | n/a (distro) | partly (ADB) | **manual only** |
| Install warning | yes | yes | not yet | no | no |
| Kernel anti-cheat control | yes | n/a | n/a | n/a | n/a |
