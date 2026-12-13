# Portmaster (GPL-3.0) on Windows and GNU/Linux

Portmaster is a per-application firewall. It sees which program opens each
connection (through the Windows Filtering Platform, or nfqueue on GNU/Linux)
and filters DNS for the whole system. That is the "which app contacted what"
view this project relies on, so it isn't reimplemented here.

## Load this project's lists

1. Download a list in plain-domain format, e.g.
   `dist/lists/bundle-default.domains.txt` (or `bundle-desktop`).
2. Portmaster > **Settings** > **Filter Lists** > **Custom Filter List**:
   enter the file's full path.
3. Keep Portmaster's own lists on as well. They cover far more domains;
   TrackerDB adds categorised, explained entries on top.

Re-download the file after `git pull` (or a release) to update it.

## Per-app rules worth setting

| App | Rule |
|---|---|
| Browsers | default; let the extension and lists do the work |
| Windows telemetry processes (`CompatTelRunner.exe`, `DeviceCensus.exe`) | Block all (`os/windows/harden.ps1` also firewalls these) |
| Game launchers with kernel anti-cheat | Block or "Prompt" if you keep them installed |
| Office / chat apps you don't trust | **Block Internet access**, then allow only the domains they need |

## Upstream

Portmaster's filter lists live in
<https://github.com/safing/intel-data> (`lists/`, CC BY-SA 4.0).
`python3 tools/upstream.py` compares TrackerDB with every tracker-category
source in its `lists/sources.yml` and drafts a report for what's missing
(`dist/upstream/report.md`).

## Dashboard

`tools/dashboard.py --portmaster` reads Portmaster's connection database
through its local API and shows which applications tried to reach trackers.

1. Portmaster > **Settings** > **Developer** > **API Keys**: add
   `<some-random-key>?read=user&write=user`.
2. `PORTMASTER_API_KEY=<some-random-key> python3 tools/dashboard.py --portmaster`

Add `--portmaster-history` if Portmaster's network history is enabled, to
include past connections as well as current ones.
