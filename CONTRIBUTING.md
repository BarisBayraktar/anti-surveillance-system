# Contributing

## Licensing

| Component | License |
|---|---|
| Device software: extension, OS scripts, install guard, tools | GPL-3.0-or-later |
| Network/server components (a future hosted resolver, TrackerDB API) | AGPL-3.0-or-later |
| TrackerDB data and the catalog | GPL-3.0-or-later |

**No CLA.** Contributions stay under the licenses above, and nobody, including
the maintainers, can relicense the community's work into a proprietary
edition. Instead, sign off each commit with the
[Developer Certificate of Origin](https://developercertificate.org):

```
git commit -s
```

Don't copy material whose license is incompatible with GPL-3.0, such as the
EasyList filter text itself (corroborate against it with `tools/verify.py`,
but don't import it).

`os/android/uad-packages.tsv` is imported from
[UAD-ng](https://github.com/Universal-Debloater-Alliance/universal-android-debloater-next-generation)
and stays under its GPL-3.0 license. Don't edit it by hand: fix the entry
upstream, then bump the pinned commit in `tools/uad.py` and run
`python3 tools/uad.py`.

## TrackerDB changes

Read `trackerdb/README.md`. In short: block endpoints by purpose, never whole
companies. Every entry needs evidence, and this must pass:

```
python3 tools/verify.py && python3 tools/build.py --strict
```

**Reviewing** (maintainers): `python3 tools/review.py --by <handle>` shows each
unreviewed entry with its evidence and a live DNS check. Press `v` only after
you checked it yourself (traffic capture, vendor docs, or a source you trust).
That sets `verified` / `verified_by`. Re-review entries older than a year.

**Upstream:** `python3 tools/upstream.py` lists corroborated entries that
Portmaster's (safing/intel-data) and AdGuard's lists don't cover yet, with
draft report text in `dist/upstream/report.md`. Read each row and check the
list's issue tracker for earlier decisions before filing.

## Catalog changes

Each alternative needs its SPDX license. `tools/build.py` derives the class
(copyleft / weak copyleft / permissive / source available / service /
proprietary). Don't label something "FOSS" because it has a public repository.

Vendor `flags` are factual statements shown to users in the install dialog.
Only add one you can back with a source: the vendor's privacy policy, its
business model, or a regulator decision.

## Scripts

Every system change needs a preview (`-WhatIf` / `--dry-run`) and an undo, and
must save the original state before it changes anything.
