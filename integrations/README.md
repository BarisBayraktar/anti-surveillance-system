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

## Firefox / LibreWolf

For [Firefox](https://www.mozilla.org/firefox/) or
[LibreWolf](https://librewolf.net), pick **one** profile and copy it as
`policies.json` into:

| OS | Path |
|---|---|
| GNU/Linux | `/etc/firefox/policies/policies.json` (LibreWolf: `/usr/lib/librewolf/distribution/`) |
| Windows | `C:\Program Files\Mozilla Firefox\distribution\policies.json` |
| macOS | `/Applications/Firefox.app/Contents/Resources/distribution/policies.json` |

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
- Google removed it from the Chrome Web Store in 2017. On Chromium it is a
  manual install from [adnauseam.io](https://adnauseam.io).

This project bundles AdNauseam as an **opt-in** profile, and its own
extension does **not** click ads. It blocks them.

## Chromium / Chrome / Brave / Edge

[`chromium/policies.json`](chromium/policies.json) force-installs
**[uBlock Origin Lite](https://chromewebstore.google.com/detail/ublock-origin-lite/ddkjiahejlhfcafbddmgiahcphecmpfh)**
(the Manifest V3 version of uBO). It also turns off metrics, Privacy Sandbox ad
topics and measurement, sign-in and sync, the password manager and autofill.
It sets encrypted DNS and HTTPS-Only, and stops WebRTC IP leaks
(`WebRtcIPHandling: disable_non_proxied_udp`). Every key is documented in the
[Chrome policy list](https://chromeenterprise.google/policies/).

| OS | How |
|---|---|
| GNU/Linux | copy to `/etc/chromium/policies/managed/` (Chrome: `/etc/opt/chrome/policies/managed/`) |
| Windows | import the keys under `HKLM\SOFTWARE\Policies\Google\Chrome` (or `Chromium`, `BraveSoftware\Brave`) |
| macOS | convert to a `.mobileconfig` or run `defaults write com.google.Chrome <key> <value>` |

Chameleon is Firefox-only. On Chromium, use the browser's own
anti-fingerprinting ([Brave Shields](https://brave.com/shields/): "Strict"),
or switch to [Firefox](https://www.mozilla.org/firefox/) or
[Mullvad Browser](https://mullvad.net/browser).

## System-wide tools

DNS resolvers and firewalls that cover every app, not just the browser:
[AdGuard Home](adguard-home/README.md) · [blocky](blocky/README.md) ·
[Portmaster](portmaster/README.md) · [RethinkDNS](rethinkdns/README.md) ·
[LuLu](lulu/README.md)
