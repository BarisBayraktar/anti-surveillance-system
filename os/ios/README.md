# iOS / iPadOS

iOS doesn't let third-party code change system telemetry settings, so this
layer is encrypted DNS filtering plus a checklist.

## 1. Encrypted, filtering DNS (system-wide, every app)

AirDrop or email `adguard-dns.mobileconfig` to the device, then go to
**Settings > General > VPN & Device Management** and install it. All DNS goes
over HTTPS to AdGuard DNS, which drops ad/tracker domains.

To use your own list instead (`dist/lists/bundle-mobile.*`), use either:
- **NextDNS**: paste `bundle-mobile.domains.txt` into the denylist and install
  NextDNS's own profile, or
- **AdGuard Home / Pi-hole** at home, with `ServerURL` in the profile pointed
  at it.

## 1b. Orbot (Tor for every app)

Install **Orbot** from the App Store, tap Start and allow the VPN. All app
traffic then goes through Tor, so your ISP and the sites you use don't see your
real IP.

- When a VPN is active it overrides the DNS profile above, and Orbot resolves
  DNS through Tor instead.
- iOS has no "block connections without VPN" switch for normal users, so if
  Orbot stops, traffic goes out directly. Check that the VPN icon is showing.
- iOS gives VPN apps little memory, so Orbot can be unstable under heavy use.
  Use bridges only when Tor is blocked on your network.

## 2. Settings checklist

| Where | Turn off |
|---|---|
| Privacy & Security > Tracking | Allow Apps to Request to Track |
| Privacy & Security > Apple Advertising | Personalized Ads |
| Privacy & Security > Analytics & Improvements | everything |
| Privacy & Security > Location Services > System Services | Significant Locations, iPhone Analytics, Routing & Traffic, Improve Maps, Location-Based Suggestions/Alerts/Ads |
| Safari > Advanced | turn ON Advanced Tracking and Fingerprinting Protection for "All Browsing" |
| Safari | turn ON Hide IP Address (trackers) |
| Siri | Siri & Dictation history: Delete; "Improve Siri & Dictation": off |
| Mail > Privacy Protection | turn ON Protect Mail Activity (blocks tracking pixels in email) |

## 3. Browser

Safari plus a content blocker. AdGuard and Wipr are both good. Or use
**Orion** (Kagi), which can run uBlock Origin on iOS.
