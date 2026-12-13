# Anti-Surveillance System

A GPL-3.0-or-later platform that makes surveillance less valuable by denying
it reliable data, in the browser, at DNS level and in the operating system.
Each layer works on its own. Together they cover what an extension alone can't
reach: apps, OS telemetry, smart TVs and phones.

```
 data      trackerdb/                 categorised, evidence-checked endpoints (single source of truth)
 browser   extension/                 per-category blocking, pixels, <a ping>, click IDs, per-tab counts
           integrations/              uBlock Origin / Chameleon / AdNauseam (opt-in) + browser policies
 network   dist/lists/                hosts, adblock, dnsmasq, unbound, Portmaster/Blokada/Pi-hole lists
 OS        os/windows                 harden.ps1 (reversible) or WinUtil privacy presets
           os/windows/kernel-anticheat.ps1   report / firewall / disable / restore ring-0 anti-cheat
           os/macos  os/android  os/ios      telemetry packs, Orbot (Tor) setup, encrypted-DNS profile
 install   install-guard/             factual privacy warning before installing from surveillance vendors
           catalog/ALTERNATIVES.md    35 categories, 186 alternatives, license-classed
 brokers   brokers/                   getting existing data deleted (BADBOOL, DROP, GDPR)
```

What's planned, and what each OS can and can't do: [ROADMAP.md](ROADMAP.md).
Not sure where to start? See [RECOMMENDED-SOFTWARE.md](RECOMMENDED-SOFTWARE.md).

## Build

```sh
python3 tools/verify.py          # corroborate TrackerDB against EasyList/EasyPrivacy/HaGeZi/Peter Lowe
python3 tools/build.py --strict  # build everything; fails on unverified entries
python3 tools/explain.py ads.example.com   # why is this blocked?
```

No dependencies beyond Python 3.11+.

## TrackerDB

Every blocked domain is an entry with owner, category, purpose, severity,
affected products, what breaks if it's blocked, and evidence. Entries are
grouped as advertising, analytics, brokers, tracking pixels, fingerprinting,
mobile SDKs, OEM, smart TV, and per-vendor OS telemetry. Anti-cheat and DRM
are separate **opt-in policy** files, because blocking them isn't a tracking
claim. Endpoints are blocked by purpose, never whole companies. Schema and
rules: [trackerdb/README.md](trackerdb/README.md).

## Browser extension (`extension/`)

Manifest V3, a single codebase for Firefox 128+ and Chromium. All blocking runs
in the browser's `declarativeNetRequest` engine, so page scripts can't bypass
it.

| Ruleset | Default | What it does |
|---|---|---|
| trackers | on | third-party requests to advertising, analytics, broker, pixel, fingerprinting and SDK endpoints |
| privacy | on | blocks `<a ping>` pings, strips `utm_*`, `fbclid`, `gclid` and other click IDs, drops Chrome's `X-Client-Data` |
| anticheat | off | anti-cheat vendor domains (breaks those games online) |
| drm | off | DRM / streaming services (breaks streaming) |

The popup shows what was blocked on the current tab, by category. The toolbar
badge shows the count.

Load it unpacked: Firefox `about:debugging` > *Load Temporary Add-on* >
`extension/manifest.json`. Chromium: `chrome://extensions` > Developer mode >
*Load unpacked*. A permanent Firefox install needs AMO signing (`web-ext sign`).

It complements uBlock Origin (cosmetic filtering, community lists). For
**Chameleon** and **AdNauseam**, see [integrations/README.md](integrations/README.md).

## DNS / firewall lists (`dist/lists/`)

| Use with | File |
|---|---|
| Portmaster (*Custom Filter List*), Pi-hole, NextDNS, RethinkDNS, Blokada | `*.domains.txt` |
| AdGuard, AdGuard Home, uBlock Origin, Blokada | `*.adblock.txt` |
| `/etc/hosts`, OpenSnitch | `*.hosts` |
| dnsmasq / OpenWrt | `*.dnsmasq.conf` |
| Unbound / pfSense / OPNsense | `*.unbound.conf` |

Each category gets its own list. There are also bundles: `bundle-default`
(everything not opt-in), `bundle-desktop`, `bundle-mobile`, `bundle-smart-tv`,
and `anticheat-*` / `drm-*` in light, moderate and max levels. Pair them with
a large community list (HaGeZi, OISD) for breadth.

## Operating systems (`os/`)

Every script saves the old values first and has an undo.

| OS | Run | Undo |
|---|---|---|
| Windows | `harden.ps1 -WhatIf`, then without (`-Hosts` optional), **or** a WinUtil preset, see [os/windows/README.md](os/windows/README.md) | `-Undo` / restore point |
| Windows anti-cheat | `kernel-anticheat.ps1` (report), `-BlockNetwork`, `-Disable` | `-UnblockNetwork`, `-Restore` |
| macOS | `os/macos/harden.sh --dry-run`, then without (`--hosts` optional) | `--undo` |
| Android | `os/android/harden.sh` over ADB (disables packages, sets private DNS) | `--undo` |
| Android + Tor | `os/android/harden.sh --orbot [--orbot-apk Orbot.apk]`: Orbot as always-on VPN with "block connections without VPN" | turn off Always-on VPN |
| iOS | `os/ios/adguard-dns.mobileconfig` + checklist in [os/ios/README.md](os/ios/README.md) (with Orbot) | remove profile |
| GNU/Linux | `gnu⁄linux-telemetry-reduction.md` | |

## Install guard (`install-guard/`)

When you start an installer from one of 29 vendors (Google, Meta, Amazon, X,
Microsoft, ByteDance, Zoom, Adobe, Tencent and others), the guard shows:

> The software you are about to install is not respecting you, it just works for oligarchs who control it! Are you sure?

followed by the vendor's characteristics and alternatives with their license
class:

```
The software you are about to install is not respecting you, it just works
for oligarchs who control it! Are you sure?

Zoom.pkg (Zoom)
  ⚠ Proprietary software
  ⚠ Sends telemetry by default

Alternatives:
  Video calls:
    Jitsi Meet      Apache-2.0     (permissive)
    BigBlueButton   LGPL-3.0-only  (weak copyleft)
    Signal          AGPL-3.0-only  (copyleft)
                                    [Install anyway]  [Move to Trash]
```

This is the default (`"style": "forceful"` under `guard` in
`catalog/alternatives.json`). Set `"style": "factual"` for a neutral "Privacy
warning" wording instead.

- **Windows** (`install-guard\windows\install.ps1`, elevated): suspends a
  matching installer started from Downloads/Desktop, asks, then resumes or
  terminates it. `-Uninstall` removes the guard.
- **macOS** (`install-guard/macos/install.sh`): a LaunchAgent watches
  Downloads and Applications, asks, and moves the item to the Trash if you
  decline. Needs `python3` (Xcode Command Line Tools). `--uninstall` removes
  it.

## Data brokers

Blocking stops new data leaving. To get existing profiles deleted, see
[brokers/README.md](brokers/README.md). It links
[BADBOOL](https://github.com/yaelwrites/Big-Ass-Data-Broker-Opt-Out-List),
California's DROP portal, and GDPR request tools.

## Older docs

`firefox-config.md`, `chromium-browser-config.md`, `portmaster-config.md`,
`android-ios-rules.md`, the `*-telemetry-reduction.md` files and
`config/*.md` come from v1 and **haven't been re-audited yet**. Parts of
`config/anti-cheat-drm-block.md` describe settings that don't exist. Prefer
the scripts above. The v1 extension, lists and README are in `legacy/`.

## License

GPL-3.0-or-later (`COPYING`). Future network components will be
AGPL-3.0-or-later. No CLA: see [CONTRIBUTING.md](CONTRIBUTING.md).
Third-party tools referenced: WinUtil (MIT, invoked, not bundled).
