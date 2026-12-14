# Anti-Surveillance System

A GPL-3.0-or-later platform that makes surveillance less valuable by denying
it reliable data, in the browser, at DNS level and in the operating system.
Each layer works on its own. Together they cover what an extension alone can't
reach: apps, OS telemetry, smart TVs and phones.

```
 data      trackerdb/                 categorised, evidence-checked endpoints (single source of truth)
 browser   extension/                 trackers, pixels, <a ping>, click IDs, bounce redirects, WebRTC leaks, CNAME cloaking
           integrations/              uBlock Origin / AdNauseam / Chameleon (opt-in) + browser policies
 network   dist/lists/                hosts, adblock, dnsmasq, unbound, Portmaster/Blokada/Pi-hole lists
           integrations/              AdGuard Home + blocky setups; Portmaster, RethinkDNS, LuLu guides
 report    tools/dashboard.py         data-exposure report across extension + DNS resolver
 OS        os/windows                 harden.ps1 (reversible) or WinUtil privacy presets
           os/windows/kernel-anticheat.ps1   report / firewall / disable / restore ring-0 anti-cheat
           os/macos  os/android  os/ios      telemetry packs, Orbot (Tor) setup, encrypted-DNS profile
 install   install-guard/             factual privacy warning before installing from surveillance vendors
           catalog/ALTERNATIVES.md    41 categories, 237 alternatives, license-classed
 brokers   brokers/                   getting existing data deleted (BADBOOL, DROP, GDPR)
```

What's planned, and what each OS can and can't do: [ROADMAP.md](ROADMAP.md).
Not sure where to start? See [RECOMMENDED-SOFTWARE.md](RECOMMENDED-SOFTWARE.md).

> **Needs a real audit and test from a human developer.** The security and
> privacy review so far was AI-assisted, and so was the testing. Nobody has
> independently audited this code, and parts of it run with admin or root
> rights. Until someone has, treat it as unreviewed:
>
> - **Windows** (`os/windows/*.ps1`, `install-guard/windows/`): the latest
>   changes (state-folder lock-down, backup allow-lists) have never run, and
>   not even been parsed by PowerShell.
> - **macOS** (`os/macos/`, `install-guard/macos/`): never run on a Mac.
> - **Android** (`os/android/harden.sh`, `install-guard/android/guard.py`):
>   tested only against a simulated `adb`, never on a real phone.
> - **GNU/Linux install guard and browser extension**: smoke-tested on one
>   machine, not reviewed line by line.
>
> Read a script before running it, use `-WhatIf` / `--dry-run` first, and
> please report anything you find (see [CONTRIBUTING.md](CONTRIBUTING.md)).

## Build

```sh
python3 tools/verify.py          # corroborate TrackerDB against EasyList/EasyPrivacy/HaGeZi/Peter Lowe
python3 tools/build.py --strict  # build everything; fails on unverified entries
python3 tools/explain.py ads.example.com   # why is this blocked?
python3 tools/dashboard.py --extension export.json --adguard http://localhost:3000 --portmaster   # data-exposure report
python3 tools/review.py --by <handle>    # maintainer review pass over TrackerDB
python3 tools/upstream.py               # what Portmaster's / AdGuard's lists miss, with draft reports
```

No dependencies beyond Python 3.11+.

## TrackerDB

Every blocked domain is an entry with owner, category, purpose, severity,
affected products, what breaks if it's blocked, and evidence. Entries are
grouped as advertising, analytics, brokers, tracking pixels, fingerprinting,
mobile SDKs, OEM (Xiaomi, Samsung, Huawei, Oppo/Realme, Vivo), smart TV (LG,
Roku, Vizio, Samba TV), and per-vendor telemetry (Microsoft, Apple, games and
GPU drivers). Each entry is corroborated automatically and can carry a
maintainer `verified` date. Anti-cheat and DRM
are separate **opt-in policy** files, because blocking them isn't a tracking
claim. Endpoints are blocked by purpose, never whole companies. Schema and
rules: [trackerdb/README.md](trackerdb/README.md).

## Browser extension (`extension/`)

Manifest V3, a single codebase for Firefox 128+ and Chromium. List blocking
runs in the browser's `declarativeNetRequest` engine, so page scripts can't
bypass it.

| Ruleset | Default | What it does |
|---|---|---|
| trackers | on | third-party requests to advertising, analytics, broker, pixel, fingerprinting and SDK endpoints |
| privacy | on | blocks `<a ping>` pings, strips `utm_*`, `fbclid`, `gclid` and other click IDs, drops Chrome's `X-Client-Data` |
| cookies | on | **cookie blocker**: removes `Cookie` / `Set-Cookie` on third-party requests, so embedded content can't recognise you across sites. Frames are left alone so embedded logins and 3-D Secure payment pages keep working |
| anticheat | off | anti-cheat vendor domains (breaks those games online) |
| drm | off | DRM / streaming services (breaks streaming) |

| Feature (popup switch) | Default | What it does |
|---|---|---|
| WebRTC IP-leak protection | on | WebRTC may only use the proxied/default route, so sites can't read your local or real IP behind a VPN |
| Bounce-redirect unwrapping | on | `google.com/url?q=…`, `l.facebook.com/l.php?u=…`, YouTube, Reddit … go straight to the destination ([trackerdb/redirectors.toml](trackerdb/redirectors.toml)); scam-warning pages such as Steam's link filter are left alone |
| CNAME-cloaked trackers | on (Firefox) | a "first-party" subdomain whose DNS CNAME points to a tracker (e.g. `metrics.shop.example → …omtrdc.net`) is blocked. Needs Firefox's `dns` API; Chromium has no equivalent. Skipped for proxied requests (Tor, SOCKS), so the lookup never bypasses the proxy's DNS |

The popup shows what was blocked on the current tab and running totals since
install. **Export for dashboard** saves those totals for `tools/dashboard.py`.
The toolbar badge shows the per-tab count where the browser supports it.

`tools/build.py` writes a package per target, because manifests and
permissions differ:

| Package | Manifest | For |
|---|---|---|
| `dist/extension/firefox/` | V3 (+ `dns`, blocking `webRequest`) | Firefox, LibreWolf, Zen, IceCat |
| `dist/extension/chromium/` | V3 | Chrome, Edge, Brave, Cromite, Chromium |
| `dist/extension/chromium-mv2/` | V2 | Helium, ungoogled-chromium and other browsers that keep Manifest V2 |
| `dist/extension/firefox-mv2/` | V2 (+ `dns`, blocking `webRequest`) | Firefox-based browsers, if you prefer MV2 |

The blocking rules are the same in every package; only the manifest
differs. The MV2 Chromium build loads `compat.js`, which turns MV2 Chromium's
callback-style APIs into promises so the same code runs unchanged. CNAME
uncloaking needs Firefox's `dns` API, so it's Firefox-only in both manifest
versions. On Helium, its bundled uBlock Origin already uncloaks CNAMEs.

Load one unpacked: Firefox `about:debugging` > *Load Temporary Add-on* > the
package's `manifest.json`. Chromium-based: `chrome://extensions` > Developer
mode > *Load unpacked* > the package folder. A permanent Firefox install
needs AMO signing (`web-ext sign`).

It complements uBlock Origin (cosmetic filtering, community lists). For
fingerprinting (Firefox's built-in protection by default, **Chameleon**
optional) and **AdNauseam**, see [integrations/README.md](integrations/README.md).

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

### System-wide resolvers and firewalls

| Tool | Platform | Setup |
|---|---|---|
| AdGuard Home | network-wide (any device) | [integrations/adguard-home](integrations/adguard-home/README.md): `docker compose up -d` + `setup.sh` adds the lists and encrypted upstreams; blocks CNAME-cloaked trackers |
| blocky | network-wide (Raspberry Pi, router) | [integrations/blocky](integrations/blocky/README.md): one `config.yml` |
| Portmaster | Windows, GNU/Linux | [integrations/portmaster](integrations/portmaster/README.md): per-app firewall + custom filter list |
| RethinkDNS | Android | [integrations/rethinkdns](integrations/rethinkdns/README.md): per-app firewall, chains to Orbot |
| LuLu | macOS | [integrations/lulu](integrations/lulu/README.md): per-app outbound firewall |

### Dashboard

`tools/dashboard.py` merges the extension's exported totals with AdGuard
Home's statistics, blocky's query log and/or **Portmaster's** connection
database. It sorts every blocked request into a TrackerDB category and owner,
then prints a summary and writes `dist/dashboard.html`. That file is your own
traffic, so it's gitignored.

With Portmaster it also shows **which application** tried to connect. Create
an API key in Portmaster (*Settings > Developer > API Keys*, entry
`<key>?read=user&write=user`), then run
`PORTMASTER_API_KEY=<key> python3 tools/dashboard.py --portmaster`. It queries
`http://127.0.0.1:817/api/v1/netquery/query` locally.

## Operating systems (`os/`)

Every script saves the old values first and has an undo.

| OS | Run | Undo |
|---|---|---|
| Windows | `harden.ps1 -WhatIf`, then without (`-Hosts` optional), **or** a WinUtil preset, see [os/windows/README.md](os/windows/README.md) | `-Undo` / restore point |
| Windows anti-cheat | `kernel-anticheat.ps1` (report), `-BlockNetwork`, `-Disable` | `-UnblockNetwork`, `-Restore` |
| macOS | `os/macos/harden.sh --dry-run`, then without (`--hosts` optional) | `--undo` |
| Android | `os/android/harden.sh --dry-run`, then without, over ADB: sets private DNS and disables known telemetry apps plus preinstalled bloat rated *Recommended* by [Universal Android Debloater](https://github.com/Universal-Debloater-Alliance/universal-android-debloater-next-generation) (`--advanced` for more, `--keep` to spare apps; apps you installed, the launcher, keyboard, browser, dialer and SMS app are never touched) | `--undo` |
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
- **GNU/Linux** (`sudo install-guard/linux/install.sh`): hooks the package
  manager and asks on the terminal before a listed package is installed.
  Saying no aborts the transaction.
  - **pacman:** pre-transaction hook, new installs only.
  - **APT:** `DPkg::Pre-Install-Pkgs`; packages already installed (upgrades)
    are skipped.
  - **Flatpak:** a wrapper for `flatpak install` in a terminal.

  Packages are matched by exact name or Flatpak ID (`linux_ids` in the
  catalog), e.g. `google-chrome-stable`, `com.spotify.Client`,
  `com.discordapp.Discord`. If it can't ask (unattended upgrades), it allows
  the install and logs it to `/var/log/ass-install-guard.log`, so automation
  never breaks. Not covered: graphical stores (GNOME Software, Discover) and
  dnf/zypper; for those run `ass-install-guard --check NAME`.
  `--uninstall` removes it.
- **Android** (`install-guard/android/guard.py`, from a computer over ADB):
  Android won't let a non-root tool stop an install, so `--watch` reacts right
  after one. When a new app from a listed vendor (`android_ids` in the
  catalog) or from the UAD bloat list appears, it shows the warning and asks
  whether to uninstall it (default: keep). `--scan` reports what is already
  installed. `--check PKG` works without a phone.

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
