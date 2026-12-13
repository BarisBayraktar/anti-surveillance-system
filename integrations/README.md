# Browser integrations: uBlock Origin, Chameleon, AdNauseam

These are enterprise policy files
([Firefox policy reference](https://mozilla.github.io/policy-templates/),
[Chrome policy reference](https://chromeenterprise.google/policies/)). The
browser applies them on start and installs the companion extensions straight
from their official stores.

| Extension | Store | Source |
|---|---|---|
| [uBlock Origin](https://ublockorigin.com) | [Firefox Add-ons](https://addons.mozilla.org/firefox/addon/ublock-origin/) | [GitHub](https://github.com/gorhill/uBlock) |
| [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) | [Chrome Web Store](https://chromewebstore.google.com/detail/ublock-origin-lite/ddkjiahejlhfcafbddmgiahcphecmpfh) | [GitHub](https://github.com/uBlockOrigin/uBOL-home) |
| [Chameleon](https://github.com/sereneblue/chameleon) | [Firefox Add-ons](https://addons.mozilla.org/firefox/addon/chameleon-ext/) | [GitHub](https://github.com/sereneblue/chameleon) |
| [AdNauseam](https://adnauseam.io) | [Firefox Add-ons](https://addons.mozilla.org/firefox/addon/adnauseam/) | [GitHub](https://github.com/dhowe/AdNauseam) |
| [Facebook Container](https://addons.mozilla.org/firefox/addon/facebook-container/) | [Firefox Add-ons](https://addons.mozilla.org/firefox/addon/facebook-container/) | [GitHub](https://github.com/mozilla/contain-facebook) |
| [Consent-O-Matic](https://github.com/cavi-au/Consent-O-Matic) | [Firefox Add-ons](https://addons.mozilla.org/firefox/addon/consent-o-matic/) · [Chrome Web Store](https://chromewebstore.google.com/detail/mdjildafknihdffpkfmmpnpoiajfjnjd) | [GitHub](https://github.com/cavi-au/Consent-O-Matic) |

### Optional add-ons (not installed by the policies)

Each extra extension makes your browser a little more unique, and several of
these overlap with what the profiles already install. Add the ones you need.

| Add-on | Firefox | Chromium | What it adds |
|---|---|---|---|
| [Privacy Badger](https://privacybadger.org) (EFF, GPL-3.0) | [Add-ons](https://addons.mozilla.org/firefox/addon/privacy-badger17/) | [Web Store](https://chromewebstore.google.com/detail/pkehgijcmpdhfbdbbnkijodmdjhbjlgp) | learns trackers by behaviour, catching ones no list has yet; fine alongside uBlock Origin |
| [SponsorBlock](https://sponsor.ajay.app) (GPL-3.0) | [Add-ons](https://addons.mozilla.org/firefox/addon/sponsorblock/) | [Web Store](https://chromewebstore.google.com/detail/mnjggcdmjocbbbhaepdhchncahnbgone) | skips sponsor segments in YouTube videos |
| [I Still Don't Care About Cookies](https://github.com/OhMyGuus/I-Still-Dont-Care-About-Cookies) (GPL-3.0) | [Add-ons](https://addons.mozilla.org/firefox/addon/istilldontcareaboutcookies/) | [Web Store](https://chromewebstore.google.com/detail/edibdbjcniadpccecjdfdjjppcpchdlm) | hides cookie banners Consent-O-Matic can't answer. It may *accept* cookies to close a banner, so keep Consent-O-Matic as the first line. Use this fork: the original "I don't care about cookies" was bought by Avast in 2022 and hasn't been updated since 2023 |
| [Don't Track Me Google](https://github.com/Rob--W/dont-track-me-google) (MIT) | [Add-ons](https://addons.mozilla.org/firefox/addon/dont-track-me-google1/) | [Web Store](https://chromewebstore.google.com/detail/gdbofhhdmcladcmmfjolgndfkpobecpg) | rewrites Google result links to point straight at the site. This project's extension already unwraps `google.com/url` redirects; this also fixes the link before you click |
| [Consumer Rights Wiki](https://github.com/FULU-Foundation/CRW-Extension) (FULU Foundation, MIT) | [Add-ons](https://addons.mozilla.org/firefox/addon/consumer-rights-wiki/) | [Web Store](https://chromewebstore.google.com/detail/consumer-rights-wiki/bppajinomefndbbmopljhbdfefnefdha) | warns when a site, product or service has an article on [consumerrights.wiki](https://consumerrights.wiki) |

## Firefox and Firefox-based browsers

These profiles work in [LibreWolf](https://librewolf.net),
[Zen Browser](https://zen-browser.app), [Firefox](https://www.mozilla.org/firefox/)
and [GNU IceCat](https://www.gnu.org/software/gnuzilla/): every Firefox-based
browser that keeps Firefox's policy engine. Pick **one** profile and
copy it as `policies.json` into:

| Browser | GNU/Linux | Windows | macOS |
|---|---|---|---|
| LibreWolf | `/usr/lib/librewolf/distribution/policies.json` | `C:\Program Files\LibreWolf\distribution\policies.json` | `/Applications/LibreWolf.app/Contents/Resources/distribution/policies.json` |
| Zen Browser | `distribution/policies.json` in Zen's install folder | `C:\Program Files\Zen Browser\distribution\policies.json` | `/Applications/Zen.app/Contents/Resources/distribution/policies.json` |
| Firefox | `/etc/firefox/policies/policies.json` | `C:\Program Files\Mozilla Firefox\distribution\policies.json` | `/Applications/Firefox.app/Contents/Resources/distribution/policies.json` |
| GNU IceCat | `distribution/policies.json` in IceCat's install folder | same, next to `icecat.exe` | `/Applications/IceCat.app/Contents/Resources/distribution/policies.json` |

- **Zen Browser:** some of Zen's own builds (such as the AppImage) already ship a
  `distribution/policies.json` with update settings. Merge the `policies`
  blocks instead of overwriting the file.
- **GNU IceCat:** IceCat keeps Firefox's policy engine (GNU's `makeicecat`
  build script doesn't remove it). It also ships LibreJS, which blocks
  non-free JavaScript and works alongside uBlock Origin.
- **[Mullvad Browser](https://mullvad.net/browser) and
  [Tor Browser](https://www.torproject.org):** don't add these policies. Any
  change to their settings or extensions makes you stand out from other users
  of the same browser.

The install-folder paths for Zen and IceCat depend on how you installed them
(package, tarball, Flatpak). Use the folder that contains the browser's
executable.

| Profile | Installs | Use when |
|---|---|---|
| [`policies.block.json`](firefox/policies.block.json) | [uBlock Origin](https://addons.mozilla.org/firefox/addon/ublock-origin/) + [Firefox fingerprinting protection](https://support.mozilla.org/kb/firefox-protection-against-fingerprinting) | **default**: give trackers nothing |
| [`policies.adnauseam.json`](firefox/policies.adnauseam.json) | [AdNauseam](https://adnauseam.io) (removes uBO) + Firefox fingerprinting protection | you also want ad-click obfuscation |
| [`policies.chameleon.json`](firefox/policies.chameleon.json) | uBlock Origin + [Chameleon](https://github.com/sereneblue/chameleon) (Firefox's protection off) | you specifically want Chameleon's spoofing controls |

All three profiles also:
- turn off telemetry, studies, Pocket, sponsored tiles and suggestions, `<a ping>` and Privacy-Preserving Attribution
- disable DRM (EME), and enable [HTTPS-Only](https://support.mozilla.org/kb/https-only-prefs) and [Total Cookie Protection](https://support.mozilla.org/kb/introducing-total-cookie-protection-standard-mode)
- turn on [Enhanced Tracking Protection](https://support.mozilla.org/kb/enhanced-tracking-protection-firefox-desktop) (trackers, cryptominers, fingerprinters, email trackers)
- set encrypted DNS ([AdGuard DNS](https://adguard-dns.io) over HTTPS)
- stop **[WebRTC](https://webrtc.org) IP leaks**: only the default route or proxied address is exposed, never local IPs (`media.peerconnection.ice.*`)
- install **[Facebook Container](https://github.com/mozilla/contain-facebook)**, which isolates Facebook, Instagram and Messenger in their own container so Meta can't follow you across other sites
- handle **cookie banners**: install [Consent-O-Matic](https://github.com/cavi-au/Consent-O-Matic) (MIT, Aarhus University), which answers consent pop-ups with "reject all". The uBlock Origin profiles also turn on uBO's and EasyList's *Cookie Notices* lists to hide the banners that remain, and subscribe uBO to this project's TrackerDB list

Check the result at `about:policies`.

## Fingerprinting: normalize, don't randomize

A fingerprint works by being **unique**. There are two ways to fight it:

| Approach | Used by | Effect |
|---|---|---|
| **Normalize**: report the same common values as many other users | [Firefox fingerprinting protection](https://support.mozilla.org/kb/firefox-protection-against-fingerprinting) (`privacy.fingerprintingProtection`), [Mullvad Browser](https://mullvad.net/browser), [Tor Browser](https://www.torproject.org) | you blend into a large crowd |
| **Randomize**: report different fake values per site or session | [Chameleon](https://github.com/sereneblue/chameleon), many "anti-fingerprint" extensions | values that match no real browser can make you *more* unique, and the extension itself becomes detectable |

So the default profiles use Firefox's own fingerprinting protection, and
Chameleon is opt-in. For the strongest protection, use
**[Mullvad Browser](https://mullvad.net/browser)** (desktop) and skip
extensions that change fingerprint values.

Don't combine Chameleon with `privacy.fingerprintingProtection`,
`privacy.resistFingerprinting` or Mullvad/Tor Browser: they fight each other.
The Chameleon profile switches Firefox's protection off for that reason.

**DRM:** EME is off, so Netflix/Spotify/Disney+ web players won't play. To
undo, set `"Enabled": true` or allow it per site in the address bar prompt.

## AdNauseam: what it actually does

[AdNauseam](https://adnauseam.io) ([source](https://github.com/dhowe/AdNauseam))
is uBlock Origin plus a component that "clicks" every blocked ad in the
background. You never see the ads, and your ad profile fills with noise.
Before you choose it:

- It **replaces** uBlock Origin. Never run both.
- Ad networks run invalid-traffic filters, and many of its clicks get
  discarded rather than billed. The main effect is noise in your profile. It
  doesn't reliably cost Google or Meta money.
- Where a click *is* billed, the advertiser pays for it. That is often a small
  business, not the ad network.
- Google removed it from the Chrome Web Store in 2017. On Chromium-based
  browsers it is a manual install from [adnauseam.io](https://adnauseam.io).
  It is a Manifest V2 extension, so it needs a browser that still supports MV2,
  such as **[Helium](https://helium.computer)**. There, turn off Helium's
  bundled uBlock Origin first, because AdNauseam replaces it.

This project bundles AdNauseam as an **opt-in** profile, and its own
extension does **not** click ads. It blocks them.

## Chromium-based browsers: Helium, Cromite, Chromium, Chrome, Brave, Edge

[`chromium/policies.json`](chromium/policies.json) force-installs
**[uBlock Origin Lite](https://chromewebstore.google.com/detail/ublock-origin-lite/ddkjiahejlhfcafbddmgiahcphecmpfh)**
(the Manifest V3 version of uBO). It also turns off metrics, Privacy Sandbox ad
topics and measurement, sign-in and sync, the password manager and autofill.
It sets encrypted DNS and HTTPS-Only, stops WebRTC IP leaks
(`WebRtcIPHandling: disable_non_proxied_udp`), blocks third-party cookies, and
force-installs [Consent-O-Matic](https://chromewebstore.google.com/detail/mdjildafknihdffpkfmmpnpoiajfjnjd)
to reject cookie banners. Every key is documented in the
[Chrome policy list](https://chromeenterprise.google/policies/).

| Browser | GNU/Linux | Windows registry | macOS preferences domain |
|---|---|---|---|
| [Helium](https://helium.computer) | `/etc/chromium/policies/managed/` | `HKLM\SOFTWARE\Policies\Helium` | `net.imput.helium` |
| [Cromite](https://github.com/uazo/cromite) | `/etc/chromium/policies/managed/` | `HKLM\SOFTWARE\Policies\Chromium` | (no macOS build) |
| Chromium / [ungoogled-chromium](https://github.com/ungoogled-software/ungoogled-chromium) | `/etc/chromium/policies/managed/` | `HKLM\SOFTWARE\Policies\Chromium` | `org.chromium.Chromium` |
| Chrome | `/etc/opt/chrome/policies/managed/` | `HKLM\SOFTWARE\Policies\Google\Chrome` | `com.google.Chrome` |
| Brave | `/etc/brave/policies/managed/` | `HKLM\SOFTWARE\Policies\BraveSoftware\Brave` | `com.brave.Browser` |

On GNU/Linux, copy `policies.json` into that folder. On Windows, create the
keys under the registry path. On macOS, put the keys in a `.mobileconfig` for
the preferences domain, or use `defaults write <domain> <key> <value>`.

- **Helium** keeps **Manifest V2** support (it carries ungoogled-chromium's
  MV2 patch), so full extensions still run there. It already bundles the full
  [uBlock Origin](https://github.com/imputnet/uBlock), Helium's own fork with
  CNAME uncloaking, not the Lite version. Remove the
  `ExtensionInstallForcelist` entry (uBlock Origin Lite) so you don't run two
  blockers. The registry key and macOS domain come from Helium's branding
  patches; on GNU/Linux Helium keeps Chromium's policy folder.
  This project's own extension has an MV2 build for Helium:
  `dist/extension/chromium-mv2/`.
- **Cromite** is built with Chromium's branding, so it reads Chromium's policy
  locations. It also applies its own privacy defaults as policies; check the
  combined result at `chrome://policy`. Cromite has built-in
  anti-fingerprinting. On Android it doesn't read policy files.

Chameleon is Firefox-only. On Chromium-based browsers, use the browser's own
anti-fingerprinting (Cromite's built-in protection,
[Brave Shields](https://brave.com/shields/): "Strict"), or switch to
[Firefox](https://www.mozilla.org/firefox/) or
[Mullvad Browser](https://mullvad.net/browser).

## System-wide tools

DNS resolvers and firewalls that cover every app, not just the browser:
[AdGuard Home](adguard-home/README.md) · [blocky](blocky/README.md) ·
[Portmaster](portmaster/README.md) · [RethinkDNS](rethinkdns/README.md) ·
[LuLu](lulu/README.md)
