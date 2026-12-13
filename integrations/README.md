# Browser integrations: uBlock Origin, Chameleon, AdNauseam

These are enterprise policy files. The browser applies them on start and
installs the companion extensions straight from their official stores.

## Firefox / LibreWolf

Pick **one** profile and copy it as `policies.json` into:

| OS | Path |
|---|---|
| Linux | `/etc/firefox/policies/policies.json` (LibreWolf: `/usr/lib/librewolf/distribution/`) |
| Windows | `C:\Program Files\Mozilla Firefox\distribution\policies.json` |
| macOS | `/Applications/Firefox.app/Contents/Resources/distribution/policies.json` |

| Profile | Installs | Use when |
|---|---|---|
| `policies.block.json` | uBlock Origin + Chameleon | default: give trackers nothing |
| `policies.adnauseam.json` | AdNauseam + Chameleon (removes uBO) | you also want ad-click obfuscation |

Both profiles also turn off telemetry, studies, Pocket, sponsored tiles and
suggestions, `<a ping>` and Privacy-Preserving Attribution. They disable DRM
(EME), enable HTTPS-Only and Total Cookie Protection, and set encrypted DNS.
Check the result at `about:policies`.

**Chameleon vs. resistFingerprinting:** don't combine Chameleon with
`privacy.resistFingerprinting=true` (or with Mullvad/Tor Browser), because they
fight each other. If you want the strongest fingerprint protection, use Mullvad
Browser and skip Chameleon.

**DRM:** EME is off, so Netflix/Spotify/Disney+ web players won't play. To
undo, set `"Enabled": true` or allow it per site in the address bar prompt.

## AdNauseam: what it actually does

AdNauseam is uBlock Origin plus a component that "clicks" every blocked ad in
the background. You never see the ads, and your ad profile fills with noise.
Before you choose it:

- It **replaces** uBlock Origin. Never run both.
- Ad networks run invalid-traffic filters, and many of its clicks get
  discarded rather than billed. The main effect is noise in your profile. It
  doesn't reliably cost Google or Meta money.
- Where a click *is* billed, the advertiser pays for it. That is often a small
  business, not the ad network.
- Google removed it from the Chrome Web Store in 2017. On Chromium it is a
  manual install from adnauseam.io.

This project bundles AdNauseam as an **opt-in** profile, and its own
extension does **not** click ads. It blocks them.

## Chromium / Chrome / Brave / Edge

`chromium/policies.json` force-installs **uBlock Origin Lite** (the Manifest V3
version of uBO). It also turns off metrics, Privacy Sandbox ad topics and
measurement, sign-in and sync, the password manager and autofill. It sets
encrypted DNS and HTTPS-Only.

| OS | How |
|---|---|
| Linux | copy to `/etc/chromium/policies/managed/` (Chrome: `/etc/opt/chrome/policies/managed/`) |
| Windows | import the keys under `HKLM\SOFTWARE\Policies\Google\Chrome` (or `Chromium`, `BraveSoftware\Brave`) |
| macOS | convert to a `.mobileconfig` or run `defaults write com.google.Chrome <key> <value>` |

Chameleon is Firefox-only. On Chromium, use the browser's own
anti-fingerprinting (Brave Shields: "Strict"), or switch to Firefox/Mullvad.
