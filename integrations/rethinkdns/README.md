# RethinkDNS (Apache-2.0) on Android

RethinkDNS runs a local VPN on the phone. That gives it a per-app firewall and
DNS filtering without root, and it can forward traffic to Orbot (Tor).

## Setup

1. Install from F-Droid or Google Play. Open **DNS** and pick a filtering
   resolver: **RethinkDNS** (choose blocklists in the app),
   **your own AdGuard Home / blocky** (`integrations/adguard-home`,
   `integrations/blocky`) as DoH/DoT, or a **NextDNS** profile with
   `dist/lists/bundle-mobile.domains.txt` pasted into the denylist.
2. **Firewall** > per app: block apps that have no reason to go online
   (keyboards, gallery, calculator); block background data for the rest.
3. **Tor through Orbot:** *Configure > Proxy > Orbot*. Orbot stays in proxy
   mode, so RethinkDNS keeps the VPN slot and both work together.
4. Android: *Settings > Network > VPN > RethinkDNS*, then turn on
   **Always-on VPN** and **Block connections without VPN**.

Android allows one VPN app at a time. Pick RethinkDNS **or** BlockAds **or**
Orbot's VPN mode, not several at once.
