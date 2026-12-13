# Windows

Two ways to cut telemetry. Pick one per machine. They change many of the same
settings, and only `harden.ps1` can put its changes back exactly.

| | `harden.ps1` (this project) | WinUtil presets (Chris Titus Tech, MIT) |
|---|---|---|
| Scope | telemetry, ads ID, activity, Bing/Cortana, Recall, Copilot, CEIP tasks, firewall | the same, plus Edge debloat, WPBT, OEM auto-installers, AppX removal |
| Undo | exact: every original value is backed up, `-Undo` | creates a System Restore point first |
| Preview | `-WhatIf` | read the preset JSON |

## harden.ps1

```powershell
.\harden.ps1 -WhatIf     # preview
.\harden.ps1 [-Hosts]    # apply
.\harden.ps1 -Undo
```

## WinUtil privacy presets

[WinUtil](https://github.com/ChrisTitusTech/winutil) runs these headless from
an elevated PowerShell. The tweak IDs were checked against WinUtil's
`config/tweaks.json` and `config/appx.json` (December 2026). WinUtil warns
about any ID a newer version no longer has.

```powershell
& ([ScriptBlock]::Create((irm https://christitus.com/win))) -Config "$PWD\winutil-privacy.json"
```

| File | Does |
|---|---|
| `winutil-privacy.json` | restore point, telemetry, activity history, consumer features, location tracking, Store search ads, Delivery Optimization P2P, WPBT (firmware-injected programs), device companion/OEM auto-installers, Edge debloat |
| `winutil-privacy-max.json` | the above, plus **removes** Windows AI (Copilot/Recall) and OneDrive, Adobe URL block list, and removes the Copilot, Bing Search, News, Weather, Start Experiences and Feedback Hub apps |

Left out on purpose: WinUtil tweaks that weaken security or aren't about
privacy (disable BitLocker, remove Edge, disable IPv6, set services to manual,
UTC time).

`irm ... | iex` runs remote code with admin rights. Read
`https://christitus.com/win` first, or download a tagged release from GitHub
and run that file instead.

## kernel-anticheat.ps1

Lists ring-0 anti-cheat drivers, shows their network connections, and can
firewall or disable them. See the script header for usage.
