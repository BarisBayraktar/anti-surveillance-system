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

Don't copy material whose license is incompatible with GPL-3.0. Examples:
CC BY-NC-SA lists such as BADBOOL (link to it instead), and the EasyList
filter text itself (corroborate against it with `tools/verify.py`, but don't
import it).

## TrackerDB changes

Read `trackerdb/README.md`. In short: block endpoints by purpose, never whole
companies. Every entry needs evidence, and this must pass:

```
python3 tools/verify.py && python3 tools/build.py --strict
```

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
