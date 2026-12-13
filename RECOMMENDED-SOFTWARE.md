# Recommended software

A short, opinionated starting point. The full list, 35 categories with
licenses, is in [catalog/ALTERNATIVES.md](catalog/ALTERNATIVES.md).

## Start here: the 30-minute setup

| Step | Desktop | Phone |
|---|---|---|
| 1. Browser | [Firefox](https://www.mozilla.org/firefox/) + [uBlock Origin](https://ublockorigin.com), or [Mullvad Browser](https://mullvad.net/browser) | [IronFox](https://gitlab.com/ironfox-oss/IronFox) / [Cromite](https://github.com/uazo/cromite) (Android), Safari + content blocker (iOS) |
| 2. Block trackers everywhere | [Portmaster](https://safing.io) (Windows/Linux), [LuLu](https://objective-see.org/products/lulu.html) (macOS) | [BlockAds](https://github.com/pass-with-high-score/blockads-android) or [RethinkDNS](https://rethinkdns.com) (Android), encrypted-DNS profile (iOS) |
| 3. Cut OS telemetry | [WinUtil](https://github.com/ChrisTitusTech/winutil) or `os/windows/harden.ps1`; `os/macos/harden.sh` | `os/android/harden.sh`; `os/ios/README.md` |
| 4. Messaging | [Signal](https://signal.org) | Signal / [Molly](https://molly.im) |
| 5. Passwords + 2FA | [KeePassXC](https://keepassxc.org) or [Bitwarden](https://bitwarden.com) | [KeePassDX](https://www.keepassdx.com), [Aegis](https://getaegis.app) / [Stratum](https://stratumauth.com) |
| 6. Hide your IP | [Mullvad VPN](https://mullvad.net) or [Tor Browser](https://www.torproject.org) | [Orbot](https://orbot.app) (always-on, block without VPN) |

## Tools this project builds on

### BlockAds (Android)
[github.com/pass-with-high-score/blockads-android](https://github.com/pass-with-high-score/blockads-android)
GPL-3.0. A system-wide ad, tracker and malware blocker that uses a local VPN
for DNS filtering: no root, no data collection. Install it from
[F-Droid](https://f-droid.org/packages/app.pwhs.blockads) or
[IzzyOnDroid](https://apt.izzysoft.de/packages/app.pwhs.blockads), and add
`dist/lists/bundle-mobile.domains.txt` as a custom filter.
Android allows one VPN at a time, so BlockAds can't run alongside Orbot's VPN
mode or RethinkDNS.

### WinUtil (Windows)
[github.com/ChrisTitusTech/winutil](https://github.com/ChrisTitusTech/winutil)
MIT. Chris Titus Tech's Windows utility for debloating, telemetry tweaks,
app installs and update control. This repo ships two privacy-only presets:

```powershell
& ([ScriptBlock]::Create((irm https://christitus.com/win))) -Config "$PWD\os\windows\winutil-privacy.json"
```

See [os/windows/README.md](os/windows/README.md) for what each preset does
and how it compares with `harden.ps1`.

## Learn the bigger picture

### FUTO: Introduction to a Self-Managed Life
[A 13 hour & 28 minute presentation by FUTO](https://wiki.futo.org/index.php/Introduction_to_a_Self_Managed_Life:_a_13_hour_%26_28_minute_presentation_by_FUTO_software)

A step-by-step guide to replacing cloud services with hardware you own: a home
server, your own email, password manager, photo backup, file sync, smart home
and more. Read it when this project's blocking is in place and you want to
stop depending on the platforms altogether. Many of the self-hosted tools it
uses (Nextcloud, Immich, Home Assistant, Syncthing, Jellyfin) are in the
catalog.

## Books & papers without Amazon or Google

| | What |
|---|---|
| [Project Gutenberg](https://www.gutenberg.org) / [Standard Ebooks](https://standardebooks.org) | public-domain books, DRM-free EPUB |
| [Open Library](https://openlibrary.org) | Internet Archive's lending library |
| [Unpaywall](https://unpaywall.org) | finds the legal open-access copy of a paper |
| [Anna's Archive](https://en.wikipedia.org/wiki/Anna%27s_Archive) | search engine across shadow libraries (LibGen, Z-Library, Sci-Hub). Much of it is copyrighted material shared without permission, so downloading it may be illegal where you live, and its domains are often seized. The Wikipedia article lists the current addresses. |

Read EPUBs with [Foliate](https://johnfactotum.github.io/foliate/) (Linux),
[Thorium](https://thorium.edrlab.org), or [KOReader](https://koreader.rocks)
(e-ink and Android) instead of Kindle.

## Choosing between alternatives

- Prefer **copyleft** (GPL, AGPL): nobody can take the code proprietary.
- **Local-first** beats hosted: data you never upload can't leak.
- A **service** with open-source clients (Proton, Tuta) is still a company
  you trust with your data. Self-hosting removes that trust.
- New projects (marked *early* or *new* in the catalog) may lack audits,
  stability and long-term maintenance.
