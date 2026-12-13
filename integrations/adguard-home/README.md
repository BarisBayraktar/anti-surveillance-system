# AdGuard Home (GPL-3.0)

A local DNS resolver for every device on your network: phones, TVs, consoles,
IoT. It answers from this project's lists and forwards everything else
encrypted.

```sh
docker compose up -d                          # then finish setup at http://localhost:3000
AGH_USER=admin AGH_PASS='…' ./setup.sh        # adds lists + Quad9 DoH/DoT upstreams
LISTS=bundle-default,smart-tv,anticheat-light ./setup.sh   # other list choices
```

- **CNAME uncloaking:** AdGuard Home checks every name in a CNAME chain
  against the lists, so `metrics.shop.example → tracker.example` is blocked
  even though the first name looks first-party.
- **Lists:** any name from `dist/lists/` works (`bundle-default`,
  `bundle-smart-tv`, `telemetry-microsoft`, …). `setup.sh` uses the `.adblock.txt` variants.
- **Dashboard:** `python3 tools/dashboard.py --adguard http://localhost:3000`
  reads AdGuard Home's statistics and sorts blocked domains by TrackerDB
  category.
- **Phones away from home:** enable DNS-over-TLS/HTTPS in *Settings >
  Encryption* (needs a domain and certificate). Then use it as Android
  Private DNS, or in `os/ios/adguard-dns.mobileconfig` (change `ServerURL`).

The list URLs point to the CodeFloe repository, so they only work once it has
been pushed. To use local files instead, serve `dist/lists/` and set
`LISTS_BASE`.
