# Recommended software

The complete guide: a quick setup first, then the tools this project builds
on, background reading, and at the end **every recommendation in every
category** with its license. The same data drives the install warning and
[catalog/ALTERNATIVES.md](catalog/ALTERNATIVES.md).

## Start here: the 30-minute setup

| Step | Desktop | Phone |
|---|---|---|
| 1. Browser | [LibreWolf](https://librewolf.net) or [Zen Browser](https://zen-browser.app), with [uBlock Origin](https://ublockorigin.com). Also good: [Firefox](https://www.mozilla.org/firefox/), [Mullvad Browser](https://mullvad.net/browser), [GNU IceCat](https://www.gnu.org/software/gnuzilla/). If you need Chromium: [Helium](https://helium.computer), [Cromite](https://github.com/uazo/cromite) | [IronFox](https://gitlab.com/ironfox-oss/IronFox) / [Cromite](https://github.com/uazo/cromite) (Android), Safari + content blocker (iOS) |
| 2. Block trackers everywhere | [Portmaster](https://safing.io) (Windows, GNU/Linux), [LuLu](https://objective-see.org/products/lulu.html) (macOS) | [BlockAds](https://github.com/pass-with-high-score/blockads-android) or [RethinkDNS](https://rethinkdns.com) (Android), encrypted-DNS profile (iOS) |
| 3. Cut OS telemetry | [WinUtil](https://github.com/ChrisTitusTech/winutil) or `os/windows/harden.ps1`; `os/macos/harden.sh` | `os/android/harden.sh`; `os/ios/README.md` |
| 4. Messaging | [Signal](https://signal.org), [SimpleX](https://simplex.chat) or [Jami](https://jami.net) | [Signal](https://signal.org) / [Molly](https://molly.im), [SimpleX](https://simplex.chat) or [Jami](https://jami.net) |
| 5. Passwords + 2FA | [KeePassXC](https://keepassxc.org), [Bitwarden](https://bitwarden.com) or [Proton Pass](https://proton.me/pass) | [KeePassDX](https://www.keepassdx.com), [Bitwarden](https://bitwarden.com) or [Proton Pass](https://proton.me/pass); [Aegis](https://getaegis.app) / [Stratum](https://stratumauth.com) for 2FA codes |
| 6. Hide your IP | [Mullvad VPN](https://mullvad.net) or [Tor Browser](https://www.torproject.org) | [Orbot](https://orbot.app) (always-on, block without VPN) |
| 7. Email aliases | [DuckDuckGo Email Protection](https://duckduckgo.com/email/), [Firefox Relay](https://relay.firefox.com), [SimpleLogin / Proton Pass](https://simplelogin.io) or [addy.io](https://addy.io): a different address for every site | same services (apps / browser extensions) |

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

### Android debloating
Both tools use ADB (USB or wireless debugging) to remove or disable
preinstalled Google, carrier and phone-maker apps without root. Removed apps
can be restored, and a factory reset brings them all back.
`os/android/harden.sh` uses UAD's list itself: it disables preinstalled apps
rated *Recommended* (`--dry-run` shows the list first, `--undo` reverts), and
`install-guard/android/guard.py --watch` warns when a listed app shows up.

- [Universal Android Debloater (UAD-ng)](https://github.com/Universal-Debloater-Alliance/universal-android-debloater-next-generation):
  GPL-3.0, Windows, macOS and GNU/Linux. It has curated per-vendor lists with
  a safety rating for each package, and undo. This is the maintained fork of
  [0x192/universal-android-debloater](https://github.com/0x192/universal-android-debloater).
- [ADB AppControl](https://adbappcontrol.com/en/): proprietary freeware
  with a friendlier GUI for browsing, disabling and uninstalling apps. It is
  free for personal use only, and decompiling is forbidden. Prefer UAD-ng.
  - [Windows app](https://adbappcontrol.com/en/pc): the paid Extended
    version adds a Debloat Wizard that suggests apps you can safely disable.
    Its [terms](https://adbappcontrol.com/en/pc/terms) say it sends
    anonymous usage statistics by default, including your device model and
    the apps you disable or uninstall. The only way to opt out is to not use
    it. The developer keeps your IP address and license key in server logs
    for up to 12 months.
  - [Android app](https://adbappcontrol.com/en/mobile) (Android 11+, APK or
    Google Play): runs ADB locally over wireless debugging, so no PC is
    needed. Its features include debloat tools, a per-app firewall and a
    shell. PRO adds batch operations and full console access. Its
    [terms](https://adbappcontrol.com/en/mobile/terms) say it checks for
    updates by sending your device model, Android version and an
    installation ID. It also has a statistics option that sends error details
    and the names of apps you removed. Turn that option off.

## Learn the bigger picture

### FUTO: Introduction to a Self-Managed Life
[A 13 hour & 28 minute presentation by FUTO](https://wiki.futo.org/index.php/Introduction_to_a_Self_Managed_Life:_a_13_hour_%26_28_minute_presentation_by_FUTO_software)

A step-by-step guide to replacing cloud services with hardware you own: a home
server, your own email, password manager, photo backup, file sync, smart home
and more. Read it when this project's blocking is in place and you want to
stop depending on the platforms altogether. Many of the self-hosted tools it
uses (Nextcloud, Immich, Home Assistant, Syncthing, Jellyfin) are in the
catalog.

### Techlore SPA Tools
[tools.techlore.tech](https://tools.techlore.tech/)

Techlore's independent directory of 140+ security, privacy and anonymity
tools (browsers, VPNs, messengers, password managers, operating systems),
filtered by category and by how far you want to go. No account needed. Its
SPA Quiz scores your current habits, and Plexus checks which apps work on
de-Googled Android. Use it as a second opinion next to this catalog.

## Books & papers without Amazon or Google

| | What |
|---|---|
| [Project Gutenberg](https://www.gutenberg.org) / [Standard Ebooks](https://standardebooks.org) | public-domain books, DRM-free EPUB |
| [Nantucket Lit](https://nantucketebooks.com/index.php) | small independent publisher of free and open-source ebooks, made with free software, DRM-free and without AI. No account needed. |
| [OpenStax](https://openstax.org) | Rice University's free, peer-reviewed college and high-school textbooks (math, science, social sciences, business) under Creative Commons licenses: read online or download the PDF, no account needed. |
| [Limerse](https://limerse.com) | visual textbooks for math, science, computer science, SAT/ACT and AP courses, built from short videos and interactive exercises. Its [privacy policy](https://limerse.com/privacy) promises no advertising or analytics cookies, and it sends no usage data at all if your browser has Global Privacy Control or Do Not Track on. It does record anonymous lesson usage, such as how far you scroll and how long you spend. Some books need an invitation or account. Closed source; pricing isn't stated. |
| [Open Library](https://openlibrary.org) | Internet Archive's lending library |
| [Unpaywall](https://unpaywall.org) | finds the legal open-access copy of a paper |
| [Anna's Archive](https://en.wikipedia.org/wiki/Anna%27s_Archive) | search engine across shadow libraries (LibGen, Z-Library, Sci-Hub). Much of it is copyrighted material shared without permission, so downloading it may be illegal where you live, and its domains are often seized. The Wikipedia article lists the current addresses. |
| [ShareMania.US](https://sharemania.us) | forum where members post music (FLAC/lossless and MP3) and video rips; the index is readable without an account. Much of it is commercial releases shared without permission, with the same legal risk as above. |
| [Soulseek](https://www.slsknet.org) | peer-to-peer network for sharing music, plus audiobooks and ebooks, straight from other users' computers. Use the free-software client [Nicotine+](https://nicotine-plus.org) (GPL-3.0-or-later) rather than the closed official one. Other peers see your IP address, and downloading copyrighted files may be illegal where you live. |
| [AudioBookBay](https://audiobookbay.lu) | torrent index for audiobooks; download with [qBittorrent](https://www.qbittorrent.org). Most of it is commercial audiobooks shared without permission, so downloading may be illegal where you live, and torrent peers see your IP address. Its domain changes often when one is seized. |

Read EPUBs with [Foliate](https://johnfactotum.github.io/foliate/) (GNU/Linux),
[Thorium](https://thorium.edrlab.org), or [KOReader](https://koreader.rocks)
(e-ink and Android) instead of Kindle.

## Everyday phone apps without ads or trackers

Small utility apps (weather, flashlight, scanner) are among the worst
location sellers on a phone: free versions ask for precise location and pass
it to ad networks and data brokers. These Android apps do the same job with
no ads or trackers.

| | What |
|---|---|
| [Breezy Weather](https://github.com/breezy-weather/breezy-weather) | replaces The Weather Channel and AccuWeather: a choice of weather sources (Open-Meteo and others), widgets and alerts. LGPL-3.0, on F-Droid and IzzyOnDroid. Give it a city instead of GPS access if you don't need live location. |
| [Omni](https://apt.izzysoft.de/fdroid/index/apk/uk.akane.omni) | replaces ad-filled flashlight, compass and ruler apps: compass with coordinates, spirit level, ruler, adjustable flashlight. GPL-3.0, on IzzyOnDroid ([source](https://github.com/FoedusProgramme/Omni)). |
| [OSS Document Scanner](https://apt.izzysoft.de/fdroid/index/apk/com.akylas.documentscanner) | replaces CamScanner and Adobe Scan: scan documents and receipts to PDF with automatic edge detection, bulk scanning, filters and offline OCR for searchable PDFs. MIT, on IzzyOnDroid ([source](https://github.com/ossappscollective/OSS-DocumentScanner)). Sync is optional: WebDAV or a local folder keeps scans off Google Drive and OneDrive. |
| [Gadgetbridge](https://gadgetbridge.org) | replaces the vendor apps for smartwatches and fitness bands (Zepp, Mi Fitness, Huawei Health, Garmin Connect, Fitbit): notifications, sleep, steps and heart rate for Amazfit, Xiaomi, Huawei, Garmin, Pebble, Fossil and more, with no account and no cloud, so health data stays on your phone. AGPL-3.0, on F-Droid ([source](https://codeberg.org/Freeyourgadget/Gadgetbridge)). Some devices need a one-time auth key taken from the vendor app first. Check the [supported devices](https://gadgetbridge.org/gadgets/) list before buying. |

## Choosing between alternatives

- Prefer **copyleft** (GPL, AGPL): nobody can take the code proprietary.
- **Local-first** beats hosted: data you never upload can't leak.
- A **service** with open-source clients (Proton, Tuta) is still a company
  you trust with your data. Self-hosting removes that trust.
- New projects (marked *early* or *new* in the catalog) may lack audits,
  stability and long-term maintenance.

<!-- BEGIN FULL CATALOG: generated by tools/build.py, do not edit by hand -->

## Every recommendation, by category (45 categories, 263 alternatives)

⭐ marks the recommended pick(s) in each category; the order is the order the install guard suggests them in.

[Web browser](#rec-browser) · [Browser add-ons](#rec-browser_addons) · [Search engine](#rec-search) · [Email](#rec-email) · [Email aliases](#rec-email_aliases) · [Messaging](#rec-messaging) · [Video calls](#rec-video_calls) · [Social networks](#rec-social) · [YouTube & video](#rec-video) · [Maps & navigation](#rec-maps) · [Cloud storage & sync](#rec-cloud) · [Phone link & nearby sharing](#rec-file_sharing) · [File sharing](#rec-p2p) · [Backup & restore](#rec-backup) · [Office suite](#rec-office) · [Notes & knowledge](#rec-notes) · [Password manager](#rec-passwords) · [Two-factor authentication](#rec-2fa) · [File & disk encryption](#rec-encryption) · [VPN & DNS](#rec-vpn_dns) · [Firewall / network monitor](#rec-firewall) · [GNU/Linux distributions](#rec-os) · [Disk & system tools](#rec-system_tools) · [Android](#rec-mobile_os) · [App store (Android)](#rec-appstore) · [Phone utilities](#rec-phone_utils) · [Keyboard](#rec-keyboard) · [Writing assistant](#rec-writing) · [Media players, servers & streaming](#rec-media) · [Music](#rec-music) · [Books & reading](#rec-books) · [Photos](#rec-photos) · [AI assistants](#rec-ai) · [Code editor & hosting](#rec-code) · [Math & scientific computing](#rec-science) · [Graphics & design](#rec-graphics) · [CAD & 3D design](#rec-cad) · [Video editing](#rec-video_edit) · [PDF](#rec-pdf) · [Antivirus / 'security suites'](#rec-antivirus) · [Games](#rec-gaming) · [Remote desktop](#rec-remote) · [News & feeds](#rec-feeds) · [Website analytics (site owners)](#rec-analytics) · [Smart home & assistants](#rec-smart_home)

<a id="rec-browser"></a>
### Web browser

**Replaces:** Google Chrome, Microsoft Edge, Opera, Yandex Browser

| | License | Class | Notes |
|---|---|---|---|
| [LibreWolf](https://librewolf.net) ⭐ | MPL-2.0 | weak copyleft | Firefox, hardened out of the box |
| [Zen Browser](https://zen-browser.app) ⭐ | MPL-2.0 | weak copyleft | Firefox-based, vertical tabs and workspaces |
| [Firefox + arkenfox user.js](https://github.com/arkenfox/user.js) | MPL-2.0 | weak copyleft | hardened prefs; or use integrations/firefox policies |
| [Mullvad Browser](https://mullvad.net/browser) | MPL-2.0 | weak copyleft | Tor Browser's anti-fingerprinting without Tor |
| [Tor Browser](https://www.torproject.org) | MPL-2.0 | weak copyleft | strongest anonymity |
| [GNU IceCat](https://www.gnu.org/software/gnuzilla/) | MPL-2.0 | weak copyleft | GNU's Firefox ESR fork, ships only free software |
| [ungoogled-chromium](https://github.com/ungoogled-software/ungoogled-chromium) | BSD-3-Clause | permissive | if you need Chromium |
| [Helium](https://helium.computer) ⭐ | GPL-3.0-only | copyleft | Chromium-based (ungoogled-chromium), keeps Manifest V2: full uBlock Origin built in (with CNAME uncloaking) |
| [IronFox](https://gitlab.com/ironfox-oss/IronFox) ⭐ | MPL-2.0 | weak copyleft | hardened Firefox for Android |
| [Cromite](https://github.com/uazo/cromite) | GPL-3.0-only | copyleft | hardened Chromium (Bromite successor) for Android, Windows and GNU/Linux |
| [Vanadium](https://github.com/GrapheneOS/Vanadium) ⭐ | GPL-2.0-only | copyleft | GrapheneOS's hardened Chromium browser and WebView; built for and bundled with GrapheneOS only |

<a id="rec-browser_addons"></a>
### Browser add-ons

**Replaces:** data-harvesting "free" extensions (coupon finders, free VPNs, PDF helpers)

| | License | Class | Notes |
|---|---|---|---|
| [uBlock Origin](https://ublockorigin.com) ⭐ | GPL-3.0-only | copyleft | blocks ads, trackers and malware; the base layer |
| [Privacy Badger](https://privacybadger.org) ⭐ | GPL-3.0-only | copyleft | EFF; learns which third parties follow you across sites and blocks them, sends Global Privacy Control |
| [Facebook Container](https://addons.mozilla.org/firefox/addon/facebook-container/) | MPL-2.0 | weak copyleft | Mozilla's Firefox add-on: keeps Facebook, Instagram and Messenger in their own container so Meta can't follow you to other sites |
| [AdNauseam](https://adnauseam.io) ⭐ | GPL-3.0-only | copyleft | uBlock Origin-based: blocks ads and quietly "clicks" them to fill your ad profile with noise. Replaces uBlock Origin (never run both); needs Manifest V2 on Chromium (e.g. Helium). See integrations/README.md for what the clicks really do |
| [Consent-O-Matic](https://github.com/cavi-au/Consent-O-Matic) ⭐ | MIT | permissive | answers cookie banners with "reject all" |
| [I Still Don't Care About Cookies](https://github.com/OhMyGuus/I-Still-Dont-Care-About-Cookies) ⭐ | GPL-3.0-only | copyleft | hides cookie banners; community fork of "I don't care about cookies", whose original was bought by Avast in 2022. It may accept cookies to make a banner go away, so prefer Consent-O-Matic |
| [SponsorBlock](https://sponsor.ajay.app) ⭐ | GPL-3.0-only | copyleft | skips sponsor segments in YouTube videos (crowd-sourced); also works in FreeTube and Tubular |
| [Don't Track Me Google](https://github.com/Rob--W/dont-track-me-google) ⭐ | MIT | permissive | removes Google's click-tracking redirects from search results |
| [Consumer Rights Wiki](https://github.com/FULU-Foundation/CRW-Extension) ⭐ | MIT | permissive | FULU Foundation; warns when a site, product or service has an article on consumerrights.wiki |
| [Snowflake (run a proxy)](https://addons.mozilla.org/firefox/addon/torproject-snowflake/) ⭐ | BSD-2-Clause | permissive | Tor Project extension: turns your browser into a proxy that helps people in censored countries reach Tor. Their traffic exits through Tor, not your IP. Chrome: Web Store ID mafpmfcccpbjnhfhjnllmmalhifmlcie |

<a id="rec-search"></a>
### Search engine

**Replaces:** Google Search, Bing

| | License | Class | Notes |
|---|---|---|---|
| [SearXNG](https://docs.searxng.org) ⭐ | AGPL-3.0-or-later | copyleft | self-hostable metasearch; public instances at searx.space |
| [Mojeek](https://www.mojeek.com) | proprietary | proprietary | independent index, no tracking |
| [Kagi](https://kagi.com) | service | service | paid, no ads |
| [DuckDuckGo](https://duckduckgo.com) | service | service | no search history or profiling; results largely from Bing; shows contextual (non-tracking) ads |

<a id="rec-email"></a>
### Email

**Replaces:** Gmail, Outlook.com, Yahoo Mail

| | License | Class | Notes |
|---|---|---|---|
| [Proton Mail](https://proton.me/mail) ⭐ | GPL-3.0-only | copyleft | E2EE hosted service; clients GPL |
| [Tuta](https://tuta.com) ⭐ | GPL-3.0-only | copyleft | E2EE hosted service; clients GPL |
| [Aster Mail](https://astermail.org) | AGPL-3.0-only | copyleft | E2EE hosted service; clients AGPL, IMAP/SMTP bridge; new (2026) |
| [Nostr Mail (Nmail)](https://nostrmail.org) | MIT | permissive | email over Nostr: your address is a key you own, not an account a provider can take away; reaches normal email through bridges. Web, Android, GNU/Linux; early (v0.x, 2026) |
| [Posteo](https://posteo.de) | service | service | cheap, anonymous payment |
| [mailbox.org](https://mailbox.org) | service | service | full suite, PGP |
| [Disroot](https://disroot.org) | service | service | non-profit, donation-funded collective: email plus cloud, chat and more, built on free software |
| [Thunderbird](https://www.thunderbird.net) ⭐ | MPL-2.0 | weak copyleft | desktop + Android client |
| [FairEmail](https://email.faircode.eu) | GPL-3.0-or-later | copyleft | privacy-focused Android client |

<a id="rec-email_aliases"></a>
### Email aliases

**Replaces:** giving your real address to every site and shop

| | License | Class | Notes |
|---|---|---|---|
| [DuckDuckGo Email Protection](https://duckduckgo.com/email/) ⭐ | service | service | free @duck.com aliases that forward to your inbox and strip email trackers |
| [Firefox Relay](https://relay.firefox.com) ⭐ | MPL-2.0 | weak copyleft | Mozilla's email masks; free tier, built into Firefox |
| [Proton (SimpleLogin / Proton Pass aliases)](https://simplelogin.io) ⭐ | AGPL-3.0-only | copyleft | SimpleLogin is Proton's alias service; Proton Pass creates an alias when it saves a login |
| [addy.io](https://addy.io) ⭐ | AGPL-3.0-only | copyleft | formerly AnonAddy; open source and self-hostable |

<a id="rec-messaging"></a>
### Messaging

**Replaces:** WhatsApp, Messenger, Telegram, WeChat, Discord, Slack

| | License | Class | Notes |
|---|---|---|---|
| [Signal](https://signal.org) ⭐ | AGPL-3.0-only | copyleft | E2EE by default, minimal metadata |
| [Molly](https://molly.im) ⭐ | AGPL-3.0-only | copyleft | hardened Signal fork for Android: encrypted local database, optional no-Google (FOSS) build |
| [SimpleX Chat](https://simplex.chat) ⭐ | AGPL-3.0-only | copyleft | no user identifiers at all |
| [Session](https://getsession.org) | GPL-3.0-only | copyleft | no phone number, messages routed over an onion network |
| [Element (Matrix)](https://element.io) | AGPL-3.0-only | copyleft | federated, Discord/Slack replacement |
| [Fluxer](https://fluxer.com) ⭐ | AGPL-3.0-only | copyleft | Discord-style servers, voice and video; self-hostable |
| [Stoat](https://stoat.chat) | AGPL-3.0-only | copyleft | Discord alternative (formerly Revolt); self-hostable |
| [Briar](https://briarproject.org) | GPL-3.0-only | copyleft | peer-to-peer, works offline over Bluetooth/Wi-Fi |
| [Jami](https://jami.net) ⭐ | GPL-3.0-or-later | copyleft | GNU package, peer-to-peer (no servers), chat + audio/video calls, no phone number |
| [Delta Chat](https://delta.chat) | GPL-3.0-only | copyleft | E2EE chat over email or chatmail servers, no phone number |
| [Conversations / Gajim (XMPP)](https://conversations.im) ⭐ | GPL-3.0-only | copyleft | federated |
| [Zulip](https://zulip.com) ⭐ | Apache-2.0 | permissive | team chat, self-hostable |
| [Mattermost](https://mattermost.com) | AGPL-3.0-only | copyleft | Slack replacement, self-hostable |

<a id="rec-video_calls"></a>
### Video calls

**Replaces:** Zoom, Google Meet, Microsoft Teams, Skype

| | License | Class | Notes |
|---|---|---|---|
| [Jitsi Meet](https://meet.jit.si) ⭐ | Apache-2.0 | permissive | no account, self-hostable |
| [BigBlueButton](https://bigbluebutton.org) | LGPL-3.0-only | weak copyleft | classes and webinars |
| [Signal](https://signal.org) | AGPL-3.0-only | copyleft | E2EE group calls |

<a id="rec-social"></a>
### Social networks

**Replaces:** Facebook, Instagram, X / Twitter, TikTok, Reddit, Threads

| | License | Class | Notes |
|---|---|---|---|
| [Mastodon](https://joinmastodon.org) ⭐ | AGPL-3.0-only | copyleft | federated microblogging |
| [Pixelfed](https://pixelfed.org) | AGPL-3.0-only | copyleft | federated photo sharing |
| [Lemmy](https://join-lemmy.org) ⭐ | AGPL-3.0-only | copyleft | federated link aggregator |
| [PeerTube](https://joinpeertube.org) ⭐ | AGPL-3.0-only | copyleft | federated video |
| [Friendica](https://friendi.ca) ⭐ | AGPL-3.0-only | copyleft | federated Facebook-style network |
| [BookWyrm](https://bookwyrm.social) ⭐ | [Anti-Capitalist Software License v1.4](https://anticapitalist.software/) | source available | federated Goodreads replacement (ActivityPub): track, review and share books. Its license restricts commercial use, so it isn't OSI/FSF free software |
| [LibRedirect](https://libredirect.github.io) | GPL-3.0-only | copyleft | browser add-on that redirects big platforms to private front-ends |

<a id="rec-video"></a>
### YouTube & video

**Replaces:** YouTube app, YouTube in Chrome

| | License | Class | Notes |
|---|---|---|---|
| [FreeTube](https://freetubeapp.io) ⭐ | AGPL-3.0-only | copyleft | desktop, local subscriptions |
| [NewPipe](https://newpipe.net) ⭐ | GPL-3.0-or-later | copyleft | Android, no Google account |
| [Tubular](https://github.com/polymorphicshade/Tubular) | GPL-3.0-or-later | copyleft | NewPipe fork with SponsorBlock |
| [LibreTube](https://libretube.dev) ⭐ | GPL-3.0-only | copyleft | Android, plays through Piped proxies so Google never sees your IP |
| [SmartTube](https://smarttubeapp.github.io) ⭐ | MIT | permissive | YouTube on Android TV / Google TV without ads, SponsorBlock built in |
| [Invidious](https://invidious.io) ⭐ | AGPL-3.0-only | copyleft | web front-end |
| [Framatube](https://framatube.org) ⭐ | service | service | PeerTube instance run by the non-profit Framasoft (PeerTube's developers) |
| [Odysee](https://odysee.com) | service | service | hosted video platform (LBRY protocol); web client MIT-licensed |
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) | Unlicense | permissive | download for offline viewing |
| [cobalt](https://cobalt.tools) | AGPL-3.0-only | copyleft | paste a link, get the video or audio file: YouTube, TikTok, Instagram, Reddit, SoundCloud and more, no ads or trackers; web app, self-hostable; API AGPL, web frontend CC-BY-NC-SA-4.0 (non-commercial) |

<a id="rec-maps"></a>
### Maps & navigation

**Replaces:** Google Maps, Apple Maps, Waze

| | License | Class | Notes |
|---|---|---|---|
| [Organic Maps](https://organicmaps.app) ⭐ | Apache-2.0 | permissive | offline, OpenStreetMap |
| [CoMaps](https://www.comaps.app) | Apache-2.0 | permissive | community fork of Organic Maps |
| [OsmAnd](https://osmand.net) | GPL-3.0-only | copyleft | offline, power-user features |

<a id="rec-cloud"></a>
### Cloud storage & sync

**Replaces:** Google Drive, OneDrive, Dropbox, iCloud Drive

| | License | Class | Notes |
|---|---|---|---|
| [Nextcloud](https://nextcloud.com) ⭐ | AGPL-3.0-or-later | copyleft | self-hosted or a hosted provider |
| [Syncthing](https://syncthing.net) | MPL-2.0 | weak copyleft | device-to-device, no server |
| [Seafile](https://www.seafile.com) | AGPL-3.0-only | copyleft | fast self-hosted sync |
| [Proton Drive](https://proton.me/drive) | GPL-3.0-only | copyleft | E2EE, open-source clients |
| [Filen](https://filen.io) | AGPL-3.0-only | copyleft | E2EE hosted cloud storage (Germany); clients AGPL for desktop, mobile, web and CLI |
| [MEGA](https://mega.io) | [MEGA Limited Code Licence](https://github.com/meganz/MEGAsync/blob/master/LICENCE.md) | source available | E2EE cloud storage, generous free tier; apps are source-available for review only (SDK is BSD-2), not free software |
| [pCloud](https://www.pcloud.com) | proprietary | proprietary | Swiss cloud storage, lifetime plans; closed source, and end-to-end encryption only for the paid "pCloud Encryption" folder |
| [Icedrive](https://icedrive.net) | proprietary | proprietary | UK cloud storage with lifetime plans; closed source, and client-side (zero-knowledge) encryption only in the encrypted folder of paid plans |

<a id="rec-file_sharing"></a>
### Phone link & nearby sharing

**Replaces:** AirDrop, Quick Share / Nearby Share, Microsoft Phone Link

| | License | Class | Notes |
|---|---|---|---|
| [LocalSend](https://localsend.org) ⭐ | Apache-2.0 | permissive | send files between any of your devices on the local network: no internet, no account; Windows, macOS, GNU/Linux, Android, iOS |
| [KDE Connect](https://kdeconnect.kde.org) ⭐ | GPL-2.0-or-later | copyleft | links phone and computer: files, clipboard, notifications, media and remote input; GNU/Linux, Windows, macOS, Android, iOS |

<a id="rec-p2p"></a>
### File sharing

**Replaces:** µTorrent / BitTorrent (ads, bundled crapware)

| | License | Class | Notes |
|---|---|---|---|
| [qBittorrent](https://www.qbittorrent.org) ⭐ | GPL-2.0-or-later | copyleft | BitTorrent client without ads: built-in search, RSS auto-download, web UI, can bind to a VPN interface so traffic stops if the VPN drops; Windows, macOS, GNU/Linux |

<a id="rec-backup"></a>
### Backup & restore

**Replaces:** Acronis True Image, Macrium Reflect, EaseUS Todo Backup

| | License | Class | Notes |
|---|---|---|---|
| [BorgBackup](https://www.borgbackup.org) ⭐ | BSD-3-Clause | permissive | deduplicating, compressed, encrypted (client-side) backups to a disk or any SSH server; command line, GNU/Linux and macOS |
| [Vorta](https://vorta.borgbase.com) ⭐ | GPL-3.0-only | copyleft | desktop GUI for BorgBackup: schedules, archive browsing and restore; GNU/Linux, macOS |
| [Timeshift](https://github.com/linuxmint/timeshift) ⭐ | GPL-2.0-or-later | copyleft | system snapshots for GNU/Linux (rsync or Btrfs): roll back a broken update; not meant for personal files |
| [Rescuezilla](https://rescuezilla.com) ⭐ | GPL-3.0-or-later | copyleft | bootable USB for full-disk images: back up, restore and clone any OS, Clonezilla-compatible, no install |

<a id="rec-office"></a>
### Office suite

**Replaces:** Microsoft Office / 365, Google Docs, Notion

| | License | Class | Notes |
|---|---|---|---|
| [LibreOffice](https://www.libreoffice.org) ⭐ | MPL-2.0 | weak copyleft | full desktop suite |
| [OnlyOffice](https://www.onlyoffice.com) | AGPL-3.0-only | copyleft | best .docx/.xlsx fidelity |
| [CryptPad](https://cryptpad.org) | AGPL-3.0-or-later | copyleft | E2EE collaborative docs in the browser |
| [Collabora Online](https://www.collaboraoffice.com) | MPL-2.0 | weak copyleft | LibreOffice for Nextcloud |
| [WordCraft](https://getartcraft.com/apps/wordcraft) | Apache-2.0 | permissive | word processor in Rust; early: v0.x, started autumn 2026, nightly builds |
| [GridCraft](https://github.com/storytold/gridcraft) | Apache-2.0 | permissive | spreadsheet in Rust; early: v0.x, started autumn 2026, nightly builds |

<a id="rec-notes"></a>
### Notes & knowledge

**Replaces:** Evernote, OneNote, Google Keep, Notion

| | License | Class | Notes |
|---|---|---|---|
| [Joplin](https://joplinapp.org) ⭐ | AGPL-3.0-or-later | copyleft | E2EE sync, Markdown |
| [Notesnook](https://notesnook.com) ⭐ | GPL-3.0-only | copyleft | E2EE sync, Evernote/Notion replacement, self-hostable sync server |
| [Logseq](https://logseq.com) | AGPL-3.0-only | copyleft | outliner, local files |
| [Trilium Notes](https://github.com/TriliumNext/Notes) | AGPL-3.0-only | copyleft | hierarchical knowledge base |
| [Standard Notes](https://standardnotes.com) | AGPL-3.0-only | copyleft | E2EE |
| [Obsidian](https://obsidian.md) ⭐ | proprietary | proprietary | closed source, but local-only: notes are plain Markdown files on your disk, no account needed; optional paid Sync is E2EE |

<a id="rec-passwords"></a>
### Password manager

**Replaces:** LastPass, 1Password, Chrome password manager

| | License | Class | Notes |
|---|---|---|---|
| [KeePassXC](https://keepassxc.org) ⭐ | GPL-3.0-only | copyleft | offline, desktop |
| [KeePassDX](https://www.keepassdx.com) ⭐ | GPL-3.0-or-later | copyleft | Android, same database format |
| [Bitwarden](https://bitwarden.com) ⭐ | GPL-3.0-only | copyleft | synced; clients GPL, server AGPL; self-host with Vaultwarden |
| [Proton Pass](https://proton.me/pass) ⭐ | GPL-3.0-only | copyleft | E2EE, aliases |
| [Have I Been Pwned](https://haveibeenpwned.com) | service | service | free check whether your email or passwords appeared in data breaches; its Pwned Passwords check is built into Bitwarden and KeePassXC |

<a id="rec-2fa"></a>
### Two-factor authentication

**Replaces:** Google Authenticator, Authy, Microsoft Authenticator

| | License | Class | Notes |
|---|---|---|---|
| [Aegis](https://getaegis.app) ⭐ | GPL-3.0-only | copyleft | Android, encrypted local vault |
| [Stratum](https://stratumauth.com) ⭐ | GPL-3.0-only | copyleft | Android + Wear OS (formerly Authenticator Pro), encrypted backups, imports from other apps |
| [Ente Auth](https://ente.io/auth) | AGPL-3.0-only | copyleft | cross-platform, E2EE backup |
| [2FAS](https://2fas.com) | GPL-3.0-only | copyleft | iOS + Android |
| [Keysmith](https://apps.kde.org/keysmith/) ⭐ | GPL-3.0-or-later | copyleft | KDE 2FA code generator (TOTP/HOTP) for the GNU/Linux desktop and Plasma Mobile; codes stay encrypted on your device (Flathub) |

<a id="rec-encryption"></a>
### File & disk encryption

**Replaces:** BitLocker, Boxcryptor, Symantec Encryption Desktop (PGP)

| | License | Class | Notes |
|---|---|---|---|
| [Cryptomator](https://cryptomator.org) ⭐ | GPL-3.0-only | copyleft | encrypted vaults for files you put in any cloud (Nextcloud, Dropbox, Google Drive…); Windows, macOS, GNU/Linux, Android, iOS |
| [VeraCrypt](https://veracrypt.io) ⭐ | Apache-2.0 AND LicenseRef-TrueCrypt-3.0 | permissive | encrypted containers, partitions and full-disk (system) encryption with hidden volumes; Windows, macOS, GNU/Linux; parts inherited from TrueCrypt keep the TrueCrypt License |
| [GnuPG](https://gnupg.org) ⭐ | GPL-3.0-or-later | copyleft | OpenPGP encryption and signing for files and email, verifies software downloads; command line, ships with most GNU/Linux distributions |
| [Kleopatra](https://apps.kde.org/kleopatra/) ⭐ | GPL-2.0-or-later | copyleft | graphical key manager and file encrypt/sign/verify for GnuPG; GNU/Linux, and Windows via Gpg4win |

<a id="rec-vpn_dns"></a>
### VPN & DNS

**Replaces:** Free VPN apps, ISP DNS, Google DNS 8.8.8.8

| | License | Class | Notes |
|---|---|---|---|
| [Orbot](https://orbot.app) ⭐ | BSD-3-Clause | permissive | Android/iOS: routes apps through Tor; use with Always-on VPN + block connections without VPN |
| [Tor (daemon) / Tor Browser](https://www.torproject.org) | BSD-3-Clause | permissive | desktop equivalent of Orbot |
| [Snowflake](https://snowflake.torproject.org) ⭐ | BSD-3-Clause | permissive | Tor bridge that disguises traffic as a video call, to get past censorship; built into Tor Browser and Orbot (choose the Snowflake bridge) |
| [Mullvad VPN](https://mullvad.net) | GPL-3.0-only | copyleft | no account, cash accepted |
| [IVPN](https://www.ivpn.net) | GPL-3.0-only | copyleft | no email needed |
| [Proton VPN](https://protonvpn.com) | GPL-3.0-only | copyleft | free tier without ads |
| [Windscribe](https://windscribe.com) | GPL-2.0-only | copyleft | VPN with open-source apps (desktop and Android GPL-2.0, iOS GPL-3.0); free tier |
| [AdGuard Home](https://adguard.com/adguard-home/overview.html) | GPL-3.0-only | copyleft | network-wide DNS filtering |
| [Pi-hole](https://pi-hole.net) | EUPL-1.2 | copyleft | network-wide DNS filtering |
| [Quad9](https://quad9.net) ⭐ | service | service | non-profit, no logs, malware filtering |

<a id="rec-firewall"></a>
### Firewall / network monitor

**Replaces:** (none: OS default allows everything outbound)

| | License | Class | Notes |
|---|---|---|---|
| [Portmaster](https://safing.io) ⭐ | GPL-3.0-only | copyleft | Windows + GNU/Linux, per-app rules, DNS filtering |
| [OpenSnitch](https://github.com/evilsocket/opensnitch) | GPL-3.0-only | copyleft | GNU/Linux, interactive per-app firewall |
| [LuLu](https://objective-see.org/products/lulu.html) | GPL-3.0-only | copyleft | macOS outbound firewall |
| [simplewall](https://github.com/henrypp/simplewall) | GPL-3.0-only | copyleft | Windows Filtering Platform front-end |
| [BlockAds](https://github.com/pass-with-high-score/blockads-android) ⭐ | GPL-3.0-only | copyleft | Android system-wide ad/tracker blocking via local-VPN DNS, no root |
| [RethinkDNS](https://rethinkdns.com) | Apache-2.0 | permissive | Android firewall + DNS, no root |
| [NetGuard](https://netguard.me) | GPL-3.0-or-later | copyleft | Android per-app firewall, no root |

<a id="rec-os"></a>
### GNU/Linux distributions

**Replaces:** Windows, macOS, ChromeOS

| | License | Class | Notes |
|---|---|---|---|
| [Mint](https://linuxmint.com) ⭐ | mixed | mixed (distribution) | easiest move from Windows (linuxmint.com) |
| [Debian](https://www.debian.org) ⭐ | mixed | mixed (distribution) | stable, community-run |
| [Arch](https://archlinux.org) ⭐ | mixed | mixed (distribution) | rolling release, minimal: you build the system up yourself |
| [Parabola](https://www.parabola.nu) ⭐ | mixed | mixed (distribution) | Arch-based, only free software (FSF-endorsed) |
| [GNU Guix](https://guix.gnu.org) ⭐ | mixed | mixed (distribution) | GNU project, declarative and reproducible, only free software (FSF-endorsed) |
| [Gentoo](https://www.gentoo.org) ⭐ | mixed | mixed (distribution) | source-based; you choose every feature with USE flags |
| [NixOS](https://nixos.org) ⭐ | mixed | mixed (distribution) | declarative, reproducible configuration with atomic rollbacks |

<a id="rec-system_tools"></a>
### Disk & system tools

**Replaces:** CCleaner, CrystalDiskMark, EaseUS Partition Master, MiniTool Partition Wizard

| | License | Class | Notes |
|---|---|---|---|
| [GParted](https://gparted.org) ⭐ | GPL-2.0-or-later | copyleft | partition editor: create, resize, move and copy partitions; also as a bootable live USB |
| [Ventoy](https://www.ventoy.net) ⭐ | GPL-3.0-or-later | copyleft | copy any number of ISO images onto one USB stick and pick one at boot: try or install several distributions without reflashing |
| [KDiskMark](https://github.com/JonMagon/KDiskMark) ⭐ | GPL-3.0-only | copyleft | disk speed benchmark (CrystalDiskMark-style) for GNU/Linux, built on fio |
| [Nexis](https://github.com/s4solutionsllc/Nexis) ⭐ | GPL-3.0-only | copyleft | actively maintained successor to Stacer, rebuilt on Qt 6: system monitor (CPU, GPU, disk SMART, battery health), cleaner with scheduled cleaning, process and service manager; GNU/Linux and macOS (PPA, AUR) |

<a id="rec-mobile_os"></a>
### Android

**Replaces:** stock Android, iOS

| | License | Class | Notes |
|---|---|---|---|
| [GrapheneOS](https://grapheneos.org) ⭐ | MIT | permissive | hardened Android for Pixel phones |
| [CalyxOS](https://calyxos.org) | Apache-2.0 | permissive | privacy Android with microG |
| [LineageOS](https://lineageos.org) ⭐ | Apache-2.0 | permissive | widest device support |
| [/e/OS](https://e.foundation) | mixed | mixed (distribution) | de-Googled Android, phones sold preinstalled |
| [Universal Android Debloater](https://github.com/Universal-Debloater-Alliance/universal-android-debloater-next-generation) ⭐ | GPL-3.0-only | copyleft | if you keep stock Android: desktop app (Windows, macOS, GNU/Linux) that removes or disables preinstalled Google, carrier and OEM apps over ADB, no root, with safety ratings and undo; maintained fork (UAD-ng) of 0x192/universal-android-debloater |

<a id="rec-appstore"></a>
### App store (Android)

**Replaces:** Google Play Store

| | License | Class | Notes |
|---|---|---|---|
| [F-Droid](https://f-droid.org) ⭐ | GPL-3.0-or-later | copyleft | FOSS-only, built from source |
| [Obtainium](https://github.com/ImranR98/Obtainium) ⭐ | GPL-3.0-only | copyleft | install updates straight from developers |
| [Accrescent](https://accrescent.app) | ISC | permissive | secure store, used by GrapheneOS |
| [Aurora Store](https://auroraoss.com) ⭐ | GPL-3.0-only | copyleft | Play Store client without a Google account |

<a id="rec-phone_utils"></a>
### Phone utilities

**Replaces:** ad-filled flashlight, compass and ruler apps, ad- and tracker-filled weather apps (The Weather Channel, AccuWeather), Facebook birthday reminders, smartwatch and fitness-band vendor apps (Zepp, Mi Fitness, Huawei Health, Garmin Connect, Fitbit)

| | License | Class | Notes |
|---|---|---|---|
| [Omni](https://github.com/FoedusProgramme/Omni) ⭐ | GPL-3.0-only | copyleft | Android toolbox: compass with coordinates, spirit level, ruler, adjustable flashlight; no ads or trackers (IzzyOnDroid) |
| [Birday](https://github.com/m-i-n-a-r/birday) ⭐ | GPL-3.0-only | copyleft | Android birthday and event reminders, kept on your phone instead of Facebook or Google Calendar |
| [Breezy Weather](https://github.com/breezy-weather/breezy-weather) ⭐ | LGPL-3.0-only | weak copyleft | Android weather app with many selectable sources (Open-Meteo and others), widgets and alerts; no ads or trackers (F-Droid, IzzyOnDroid) |
| [Gadgetbridge](https://gadgetbridge.org) ⭐ | AGPL-3.0-only | copyleft | Android companion app for smartwatches and fitness bands (Amazfit/Zepp, Xiaomi, Huawei, Garmin, Pebble, Fossil and more) without the vendor's app or cloud; health data stays on your phone; some devices need a one-time key from the vendor app (F-Droid) |

<a id="rec-keyboard"></a>
### Keyboard

**Replaces:** Gboard, SwiftKey, Grammarly Keyboard

| | License | Class | Notes |
|---|---|---|---|
| [HeliBoard](https://github.com/Helium314/HeliBoard) ⭐ | GPL-3.0-only | copyleft | offline, no network permission |
| [FlorisBoard](https://florisboard.org) | Apache-2.0 | permissive | modern, offline |
| [FUTO Keyboard](https://keyboard.futo.org) | source-available | source available | offline swipe + voice |

<a id="rec-writing"></a>
### Writing assistant

**Replaces:** Grammarly, Microsoft Editor

| | License | Class | Notes |
|---|---|---|---|
| [LanguageTool](https://languagetool.org) ⭐ | LGPL-2.1-or-later | weak copyleft | self-hostable grammar checker |
| [Harper](https://writewithharper.com) | Apache-2.0 | permissive | fully offline grammar checker |

<a id="rec-media"></a>
### Media players, servers & streaming

**Replaces:** Plex, Windows Media Player, iTunes, TV Time, Streamlabs Desktop

| | License | Class | Notes |
|---|---|---|---|
| [VLC](https://www.videolan.org) ⭐ | GPL-2.0-or-later | copyleft | plays everything |
| [mpv](https://mpv.io) ⭐ | GPL-2.0-or-later | copyleft | minimal, scriptable |
| [Jellyfin](https://jellyfin.org) ⭐ | GPL-2.0-only | copyleft | Plex replacement, no account |
| [Kodi](https://kodi.tv) ⭐ | GPL-2.0-or-later | copyleft | home-theatre front-end |
| [Syncplay](https://syncplay.pl) ⭐ | Apache-2.0 | permissive | watch together in sync over mpv/VLC/MPC, replaces Teleparty-style party features |
| [Nuvio](https://nuvio.tv) ⭐ | GPL-3.0-only | copyleft | media hub for Android, Android TV, webOS/Tizen (desktop in alpha); content comes from add-ons you choose |
| [Stremio](https://www.stremio.com) ⭐ | mixed | mixed (distribution) | core MIT, apps GPL, but the bundled streaming server is closed source and sync needs an account; content comes from add-ons you choose |
| [Showly](https://github.com/trakt/showly) ⭐ | GPL-3.0-only | copyleft | Android tracker for TV shows and movies you watch; syncs through a Trakt account, so your watch history lives on Trakt's servers |
| [OBS Studio](https://obsproject.com) ⭐ | GPL-2.0-or-later | copyleft | record your screen and stream live to Twitch, YouTube, PeerTube or Owncast |

<a id="rec-music"></a>
### Music

**Replaces:** Spotify, Apple Music, Amazon Music, YouTube Music

| | License | Class | Notes |
|---|---|---|---|
| [Navidrome](https://www.navidrome.org) ⭐ | GPL-3.0-only | copyleft | self-hosted music streaming |
| [Strawberry](https://www.strawberrymusicplayer.org) | GPL-3.0-or-later | copyleft | desktop library player |
| [Elisa](https://apps.kde.org/elisa/) ⭐ | LGPL-3.0-or-later | weak copyleft | KDE music player, simple local library |
| [fooyin](https://fooyin.org) ⭐ | GPL-3.0-only | copyleft | customisable desktop music player (foobar2000-style) |
| [OpenTune](https://github.com/justshivv/Opentune) | GPL-3.0-only | copyleft | Android; unofficial YouTube Music client: no ads, no Google account, synced lyrics, background play. Google can break unofficial clients at any time |
| [Metrolist](https://github.com/MetrolistGroup/Metrolist) | GPL-3.0-only | copyleft | Android, iOS and desktop; unofficial YouTube Music client: no ads, no Google account. Google can break unofficial clients at any time |
| [SimpMusic](https://github.com/maxrave-dev/SimpMusic) | GPL-3.0-only | copyleft | cross-platform; unofficial YouTube Music client: no ads, no Google account, SponsorBlock, lyrics. Google can break unofficial clients at any time |
| [InnerTune](https://github.com/z-huang/InnerTune) | GPL-3.0-only | copyleft | Android; unofficial YouTube Music client: no ads, no Google account (the project OpenTune and Metrolist grew from). Google can break unofficial clients at any time |
| [Harmony Music](https://github.com/anandnet/Harmony-Music) | GPL-3.0-only | copyleft | Android, Windows, GNU/Linux; unofficial YouTube Music client: no ads, no Google account. Google can break unofficial clients at any time |
| [Funkwhale](https://www.funkwhale.audio) | AGPL-3.0-only | copyleft | federated music/podcasts |
| [Bandcamp](https://bandcamp.com) | proprietary | proprietary | buy DRM-free from artists |
| [AntennaPod](https://antennapod.org) ⭐ | GPL-3.0-or-later | copyleft | podcasts on Android |
| [Kasts](https://apps.kde.org/kasts/) ⭐ | GPL-2.0-only OR GPL-3.0-only | copyleft | KDE podcast app for GNU/Linux desktop and mobile (Plasma Mobile), also Windows and Android; can sync with gpodder.net or Nextcloud |

<a id="rec-books"></a>
### Books & reading

**Replaces:** Goodreads, Amazon Kindle, Google Play Books

| | License | Class | Notes |
|---|---|---|---|
| [BookWyrm](https://bookwyrm.social) ⭐ | [Anti-Capitalist Software License v1.4](https://anticapitalist.software/) | source available | federated Goodreads replacement (ActivityPub): track, review and share books. Its license restricts commercial use, so it isn't OSI/FSF free software |
| [Internet Archive](https://archive.org) ⭐ | service | service | non-profit library: Wayback Machine, Open Library lending, public-domain books, audio and video |
| [Project Gutenberg](https://www.gutenberg.org) ⭐ | service | service | 70,000+ public-domain e-books, no DRM |
| [Standard Ebooks](https://standardebooks.org) ⭐ | service | service | carefully edited public-domain e-books |
| [Aftergleam](https://aftergleam.app) ⭐ | GPL-3.0-or-later | copyleft | Android reader for new research papers: ranks them with a model trained on your phone, no account, nothing leaves the device (F-Droid) |
| [KOReader](https://koreader.rocks) ⭐ | AGPL-3.0-only | copyleft | e-reader app for e-ink devices and Android |
| [Foliate](https://johnfactotum.github.io/foliate/) ⭐ | GPL-3.0-only | copyleft | EPUB reader for GNU/Linux |
| [Thorium Reader](https://thorium.edrlab.org) ⭐ | BSD-3-Clause | permissive | EPUB/PDF reader for Windows, macOS, GNU/Linux |
| [calibre](https://calibre-ebook.com) ⭐ | GPL-3.0-only | copyleft | e-book library manager: convert between EPUB, MOBI/AZW3, PDF and more, edit metadata and books, send to e-readers over USB or Wi-Fi; Windows, macOS, GNU/Linux |

<a id="rec-photos"></a>
### Photos

**Replaces:** Google Photos, iCloud Photos, Amazon Photos

| | License | Class | Notes |
|---|---|---|---|
| [Immich](https://immich.app) ⭐ | AGPL-3.0-only | copyleft | self-hosted Google Photos replacement |
| [Ente Photos](https://ente.io) | AGPL-3.0-only | copyleft | E2EE hosted photos |
| [PhotoPrism](https://www.photoprism.app) | AGPL-3.0-only | copyleft | self-hosted, AI tagging locally |
| [Fossify Gallery](https://github.com/FossifyOrg/Gallery) | GPL-3.0-only | copyleft | offline Android gallery |

<a id="rec-ai"></a>
### AI assistants

**Replaces:** ChatGPT, Gemini, Copilot, Meta AI

| | License | Class | Notes |
|---|---|---|---|
| [Ollama](https://ollama.com) | MIT | permissive | run open-weight models locally |
| [llama.cpp](https://github.com/ggml-org/llama.cpp) | MIT | permissive | local inference engine |
| [Jan](https://jan.ai) | Apache-2.0 | permissive | offline desktop chat app |
| [Open WebUI](https://openwebui.com) | source-available | source available | self-hosted chat front-end; BSD-3 with a branding clause since 2025, so not OSI-approved |

<a id="rec-code"></a>
### Code editor & hosting

**Replaces:** Visual Studio Code, GitHub

| | License | Class | Notes |
|---|---|---|---|
| [Zed](https://zed.dev) ⭐ | GPL-3.0-or-later | copyleft | fast native editor; turn off telemetry and AI features in settings |
| [Kate](https://kate-editor.org) ⭐ | LGPL-2.0-or-later | weak copyleft | KDE editor |
| [GNU Emacs](https://www.gnu.org/software/emacs/) ⭐ | GPL-3.0-or-later | copyleft | extensible editor, GNU project |
| [VSCodium](https://vscodium.com) | MIT | permissive | VS Code without Microsoft telemetry |
| [Neovim](https://neovim.io) | Apache-2.0 | permissive | terminal editor |
| [Forgejo](https://forgejo.org) ⭐ | GPL-3.0-or-later | copyleft | self-hosted Git forge |
| [Codeberg](https://codeberg.org) ⭐ | service | service | non-profit Forgejo hosting |
| [CodeFloe](https://codefloe.com) ⭐ | service | service | community Forgejo hosting |
| [GitLab CE](https://about.gitlab.com/install/?version=ce) | MIT | permissive | self-hosted Community Edition (not gitlab.com) |

<a id="rec-science"></a>
### Math & scientific computing

**Replaces:** MATLAB, Mathematica, SPSS

| | License | Class | Notes |
|---|---|---|---|
| [GNU Octave](https://octave.org) ⭐ | GPL-3.0-or-later | copyleft | MATLAB-compatible language, runs most .m files |
| [Scilab](https://www.scilab.org) | GPL-2.0-only | copyleft | numerical computing, Simulink-like Xcos |
| [R](https://www.r-project.org) | GPL-2.0-or-later | copyleft | statistics (SPSS replacement) |
| [GNU PSPP](https://www.gnu.org/software/pspp/) ⭐ | GPL-3.0-or-later | copyleft | SPSS replacement: reads .sav files, same syntax, statistics with a spreadsheet-style GUI |
| [Jupyter](https://jupyter.org) ⭐ | BSD-3-Clause | permissive | notebooks for Python, Julia, R, Octave |
| [IPython](https://ipython.org) ⭐ | BSD-3-Clause | permissive | interactive Python shell with completion and magics; the Python kernel behind Jupyter |
| [Maxima](https://maxima.sourceforge.io) | GPL-2.0-only | copyleft | computer algebra (Mathematica-style symbolic math) |
| [Qalculate!](https://qalculate.github.io) ⭐ | GPL-2.0-or-later | copyleft | desktop calculator with units, currency conversion, symbolic math and plotting; Windows, macOS, GNU/Linux |
| [SAOImage DS9](https://ds9.si.edu) ⭐ | GPL-3.0-or-later | copyleft | astronomical image viewer for FITS data, from the Smithsonian Astrophysical Observatory |
| [Stellarium](https://stellarium.org) ⭐ | GPL-2.0-or-later | copyleft | planetarium: a realistic 3D sky with 600,000+ stars, telescope control; Windows, macOS, GNU/Linux |
| [StellarSolver](https://github.com/rlancaste/stellarsolver) ⭐ | GPL-3.0-or-later | copyleft | offline astrometric plate solver and star extractor (from astrometry.net and SEP), used by KStars/Ekos |

<a id="rec-graphics"></a>
### Graphics & design

**Replaces:** Adobe Photoshop, Adobe Illustrator, Figma, Canva

| | License | Class | Notes |
|---|---|---|---|
| [GIMP](https://www.gimp.org) ⭐ | GPL-3.0-or-later | copyleft | raster editing |
| [Krita](https://krita.org) | GPL-3.0-or-later | copyleft | digital painting |
| [Inkscape](https://inkscape.org) | GPL-2.0-or-later | copyleft | vector graphics |
| [darktable](https://www.darktable.org) | GPL-3.0-or-later | copyleft | RAW photo (Lightroom replacement) |
| [Penpot](https://penpot.app) | MPL-2.0 | weak copyleft | Figma replacement, self-hostable |
| [Blender](https://www.blender.org) | GPL-2.0-or-later | copyleft | 3D, VFX |
| [ArtCraft](https://getartcraft.com) | Apache-2.0 | permissive | AI image/video crafting (2D + 3D staging); app is open source, but generation runs on cloud models, so prompts and images go to those providers |
| [PhotoCraft](https://getartcraft.com/apps/photocraft) | Apache-2.0 | permissive | Photoshop-style editor in Rust; early: v0.x, started autumn 2026 |
| [LightCraft](https://getartcraft.com/apps/lightcraft) | Apache-2.0 | permissive | non-destructive photo editor (Lightroom-style); early: v0.x, started autumn 2026, nightly builds |
| [VectorCraft](https://getartcraft.com/apps/vectorcraft) | Apache-2.0 | permissive | vector art (Illustrator-style); early: v0.x, started autumn 2026, nightly builds |

<a id="rec-cad"></a>
### CAD & 3D design

**Replaces:** AutoCAD, Fusion 360, SolidWorks

| | License | Class | Notes |
|---|---|---|---|
| [FreeCAD](https://www.freecad.org) ⭐ | LGPL-2.0-or-later | weak copyleft | parametric 3D CAD |
| [LibreCAD](https://librecad.org) | GPL-2.0-only | copyleft | 2D drafting (AutoCAD-style) |
| [CADCraft](https://github.com/storytold/cadcraft) | Apache-2.0 | permissive | CAD and drafting in Rust; early: v0.x, started autumn 2026, nightly builds |

<a id="rec-video_edit"></a>
### Video editing

**Replaces:** Adobe Premiere, CapCut, Camtasia

| | License | Class | Notes |
|---|---|---|---|
| [Kdenlive](https://kdenlive.org) ⭐ | GPL-3.0-or-later | copyleft | full non-linear editor |
| [Shotcut](https://shotcut.org) | GPL-3.0-or-later | copyleft | simple editor |
| [Audacity](https://www.audacityteam.org) | GPL-3.0-only | copyleft | audio editing |
| [Glaxnimate](https://glaxnimate.org) | GPL-3.0-or-later | copyleft | KDE vector animation & motion graphics (Lottie, SVG, GIF); After Effects-style |
| [FilmCraft](https://getartcraft.com/apps/filmcraft) | Apache-2.0 | permissive | non-linear video editor in Rust; early: v0.x, started autumn 2026, nightly builds |
| [EffectCraft](https://getartcraft.com/apps/effectcraft) | Apache-2.0 | permissive | motion graphics & compositing (After Effects-style); early: v0.x, started autumn 2026, nightly builds |

<a id="rec-pdf"></a>
### PDF

**Replaces:** Adobe Acrobat Reader, CamScanner, Adobe Scan

| | License | Class | Notes |
|---|---|---|---|
| [Okular](https://okular.kde.org) ⭐ | GPL-2.0-or-later | copyleft | read, annotate, sign |
| [SumatraPDF](https://www.sumatrapdfreader.org) | GPL-3.0-only | copyleft | tiny Windows reader |
| [Stirling-PDF](https://github.com/Stirling-Tools/Stirling-PDF) | MIT | permissive | self-hosted PDF toolbox |
| [OSS Document Scanner](https://github.com/ossappscollective/OSS-DocumentScanner) ⭐ | MIT | permissive | Android/iOS: scan documents and receipts to PDF with automatic edge detection, bulk scanning, offline (IzzyOnDroid) |
| [PdfCraft](https://getartcraft.com/apps/pdfcraft) | Apache-2.0 | permissive | PDF reader & editor in Rust; early: v0.x, started autumn 2026, nightly builds |

<a id="rec-antivirus"></a>
### Antivirus / 'security suites'

**Replaces:** Avast, AVG, Norton, McAfee

| | License | Class | Notes |
|---|---|---|---|
| [ClamAV](https://www.clamav.net) ⭐ | GPL-2.0-only | copyleft | on-demand scanning |

<a id="rec-gaming"></a>
### Games

**Replaces:** Riot Vanguard games, launchers with kernel anti-cheat

| | License | Class | Notes |
|---|---|---|---|
| [GOG / GOG Galaxy](https://www.gog.com) ⭐ | proprietary | proprietary | DRM-free purchases |
| [itch.io](https://itch.io) ⭐ | proprietary | proprietary | DRM-free indie games |
| [Heroic Games Launcher](https://heroicgameslauncher.com) ⭐ | GPL-3.0-only | copyleft | open launcher for GOG/Epic/Amazon libraries |
| [Lutris](https://lutris.net) ⭐ | GPL-3.0-or-later | copyleft | GNU/Linux game manager |
| [Amethyst Mod Manager](https://github.com/ChrisDKN/Amethyst-Mod-Manager) ⭐ | GPL-3.0-only | copyleft | GNU/Linux-native mod manager (Mod Organizer 2 style): Nexus collections, Wabbajack lists, LOOT sorting |

<a id="rec-remote"></a>
### Remote desktop

**Replaces:** TeamViewer, AnyDesk, Chrome Remote Desktop

| | License | Class | Notes |
|---|---|---|---|
| [RustDesk](https://rustdesk.com) | AGPL-3.0-only | copyleft | self-hostable relay |

<a id="rec-feeds"></a>
### News & feeds

**Replaces:** Google News, Facebook feed

| | License | Class | Notes |
|---|---|---|---|
| [FreshRSS](https://freshrss.org) ⭐ | AGPL-3.0-only | copyleft | self-hosted reader |
| [Miniflux](https://miniflux.app) | Apache-2.0 | permissive | minimal self-hosted reader |
| [Feeder](https://github.com/spacecowboy/Feeder) ⭐ | GPL-3.0-or-later | copyleft | Android RSS |
| [FeedFlow](https://www.feedflow.dev) ⭐ | Apache-2.0 | permissive | minimalist RSS reader for Android, iOS, macOS, Windows and GNU/Linux; syncs through iCloud, Dropbox, Google Drive, FreshRSS, Miniflux, Feedbin or BazQux, no account of its own |
| [NetNewsWire](https://netnewswire.com) | MIT | permissive | macOS/iOS RSS |
| [Aftergleam](https://aftergleam.app) ⭐ | GPL-3.0-or-later | copyleft | Android reader for new research papers: ranks them with a model trained on your phone, no account, nothing leaves the device (F-Droid) |

<a id="rec-analytics"></a>
### Website analytics (site owners)

**Replaces:** Google Analytics, Meta Pixel, Hotjar

| | License | Class | Notes |
|---|---|---|---|
| [Plausible](https://plausible.io) | AGPL-3.0-only | copyleft | cookieless |
| [Umami](https://umami.is) | MIT | permissive | cookieless, self-hosted |
| [GoatCounter](https://www.goatcounter.com) | EUPL-1.2 | copyleft | tiny, cookieless |
| [Matomo](https://matomo.org) | GPL-3.0-or-later | copyleft | full GA replacement |

<a id="rec-smart_home"></a>
### Smart home & assistants

**Replaces:** Alexa, Google Home, Ring

| | License | Class | Notes |
|---|---|---|---|
| [Home Assistant](https://www.home-assistant.io) ⭐ | Apache-2.0 | permissive | local control, works offline |
| [Frigate](https://frigate.video) | MIT | permissive | local camera NVR instead of cloud doorbells |

<!-- END FULL CATALOG -->
