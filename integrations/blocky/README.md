# blocky (Apache-2.0)

A single small binary or container, configured from one YAML file. A good
choice for a Raspberry Pi or router.

```sh
docker compose up -d
```

- `config.yml` blocks `bundle-default` and forwards everything else to Quad9
  over DoH/DoT. Uncomment `smart-tv` (and add it under `clientGroupsBlock`)
  for TVs.
- **CNAME uncloaking:** blocky also checks the CNAME targets in an answer
  against the denylists, so disguised first-party trackers are blocked.
- **Query log:** written to `./logs` as CSV, which the dashboard reads:
  `python3 tools/dashboard.py --blocky-log integrations/blocky/logs`.
- Field names follow blocky v0.24+ (`denylists`). Older versions call it
  `blackLists`.
