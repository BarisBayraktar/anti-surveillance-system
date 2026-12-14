# SPDX-License-Identifier: GPL-3.0-or-later
<#
.SYNOPSIS
  Find, disable or restore kernel-mode anti-cheat drivers on this PC.

.DESCRIPTION
  Kernel anti-cheat runs with ring-0 privileges, often from boot. This script
  lists the known ones that are installed and can set them to Disabled
  (Start=4) so they no longer load. The previous start type is saved, and
  -Restore puts it back.

  Games that require the driver will refuse to start or go online while it is
  disabled. That's the trade-off. Uninstalling the game is the cleaner fix.

  The default report shows, per component: privilege (KERNEL / user), start
  type, whether it is running, and its current network connections.

  -BlockNetwork adds outbound firewall rules for the components' user-mode
  service executables. It's the milder option: the game may still start, but
  the service can't phone home. Kernel drivers themselves aren't processes and
  can't be firewalled by program, so use -Disable for those.

.EXAMPLE
  .\kernel-anticheat.ps1                  # report only (default, changes nothing)
  .\kernel-anticheat.ps1 -BlockNetwork    # firewall the user-mode services
  .\kernel-anticheat.ps1 -UnblockNetwork  # remove those firewall rules
  .\kernel-anticheat.ps1 -Disable         # stop the drivers loading
  .\kernel-anticheat.ps1 -Restore         # undo -Disable
#>
[CmdletBinding(SupportsShouldProcess)]
param([switch]$Disable, [switch]$Restore, [switch]$BlockNetwork, [switch]$UnblockNetwork)
$FwGroup = 'AntiSurveillance-AntiCheat'
$ErrorActionPreference = 'Stop'

# Service name -> product
$Known = [ordered]@{
    'vgk'                = 'Riot Vanguard (kernel driver, loads at boot)'
    'vgc'                = 'Riot Vanguard (user service)'
    'EasyAntiCheat'      = 'Easy Anti-Cheat (Epic)'
    'EasyAntiCheat_EOS'  = 'Easy Anti-Cheat (Epic Online Services)'
    'BEService'          = 'BattlEye (service)'
    'BEDaisy'            = 'BattlEye (kernel driver)'
    'mhyprot2'           = 'miHoYo/HoYoverse protect driver'
    'mhyprot3'           = 'miHoYo/HoYoverse protect driver'
    'FACEIT'             = 'FACEIT Anti-Cheat (kernel driver)'
    'FACEITService'      = 'FACEIT Anti-Cheat (service)'
    'ACE-BASE'           = 'Tencent Anti-Cheat Expert'
    'ACE-GAME'           = 'Tencent Anti-Cheat Expert'
    'xhunter1'           = 'XIGNCODE3 (Wellbia)'
    'npggsvc'            = 'nProtect GameGuard'
    'PnkBstrA'           = 'PunkBuster'
    'PnkBstrB'           = 'PunkBuster'
    'EAAntiCheatService' = 'EA Javelin Anti-Cheat'
}

$StateDir = Join-Path $env:ProgramData 'AntiSurveillance'
$Backup = Join-Path $StateDir 'anticheat-backup.json'
$RegRoot = 'HKLM:\SYSTEM\CurrentControlSet\Services'

if (($Disable -or $Restore -or $BlockNetwork -or $UnblockNetwork) -and -not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
        ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run elevated to change drivers.'
}

# ProgramData lets standard users create files in new subfolders, and they own
# what they create. So a non-admin could plant a backup or script here that
# this elevated code would then trust. Refuse anything not owned by an
# administrator (or links), then limit the folder to SYSTEM + Administrators
# (Users may only read).
function Protect-StateDir([string]$Dir) {
    $me = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $trusted = @('S-1-5-18', 'S-1-5-32-544', $me)
    if (-not (Test-Path -LiteralPath $Dir)) { New-Item -ItemType Directory -Path $Dir | Out-Null }
    # A junction here would make Set-Acl below change some other folder.
    if ((Get-Item -LiteralPath $Dir -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "$Dir is a link or junction. Check it, delete it, then run again."
    }
    # Lock first, check second: once Users can only read, nothing new can
    # appear between the check and the moment this script trusts the folder.
    $acl = New-Object Security.AccessControl.DirectorySecurity
    $acl.SetAccessRuleProtection($true, $false)
    foreach ($r in @(@('S-1-5-18', 'FullControl'), @('S-1-5-32-544', 'FullControl'), @('S-1-5-32-545', 'ReadAndExecute'))) {
        $acl.AddAccessRule((New-Object Security.AccessControl.FileSystemAccessRule(
            (New-Object Security.Principal.SecurityIdentifier $r[0]), $r[1],
            'ContainerInherit, ObjectInherit', 'None', 'Allow')))
    }
    Set-Acl -LiteralPath $Dir -AclObject $acl
    # Files planted earlier keep their owner (and the owner can always change
    # their permissions back), so anything not owned by an admin is refused.
    $items = @(Get-Item -LiteralPath $Dir -Force) + @(Get-ChildItem -LiteralPath $Dir -Recurse -Force)
    foreach ($i in $items) {
        if ($i.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "$($i.FullName) is a link or junction. Check it, delete $Dir, then run again."
        }
        $owner = (Get-Acl -LiteralPath $i.FullName).GetOwner([Security.Principal.SecurityIdentifier]).Value
        if ($trusted -notcontains $owner) {
            throw "$($i.FullName) is owned by $owner, not an administrator, so it may have been planted. Check it, delete $Dir, then run again."
        }
    }
}

# Only names this script knows and valid start types: the backup is data.
function Test-Entry($e) { $Known.Contains("$($e.name)") -and "$($e.start)" -match '^[0-4]$' }

if ($Restore) {
    if (-not (Test-Path $Backup)) { throw "No backup at $Backup." }
    Protect-StateDir $StateDir
    foreach ($e in (Get-Content $Backup -Raw | ConvertFrom-Json)) {
        if (-not (Test-Entry $e)) { Write-Warning "Skipping unexpected backup entry: $($e.name) = $($e.start)"; continue }
        if ($PSCmdlet.ShouldProcess($e.name, "Restore Start=$($e.start)")) {
            Set-ItemProperty "$RegRoot\$($e.name)" -Name Start -Value $e.start -Type DWord
        }
    }
    Remove-Item $Backup
    Write-Host 'Restored. Reboot for drivers to load again.'
    return
}

if ($UnblockNetwork) {
    if ($PSCmdlet.ShouldProcess($FwGroup, 'Remove firewall rules')) {
        Get-NetFirewallRule -Group $FwGroup -ErrorAction SilentlyContinue | Remove-NetFirewallRule
    }
    Write-Host 'Anti-cheat firewall rules removed.'
    return
}

function Resolve-Image($raw) {
    if (-not $raw) { return $null }
    $p = $raw.Trim('"') -replace '^\\\?\?\\', '' -replace '^\\SystemRoot\\', "$env:SystemRoot\" `
        -replace '^System32\\', "$env:SystemRoot\System32\"
    $p = [Environment]::ExpandEnvironmentVariables(($p -split '"')[0].Trim())
    if ($p -match '^(.+?\.(exe|sys))\b') { $p = $Matches[1] }
    return $p
}

$found = foreach ($name in $Known.Keys) {
    $key = "$RegRoot\$name"
    if (Test-Path $key) {
        $p = Get-ItemProperty $key
        $kernel = $p.Type -in 1, 2  # 1 = kernel driver, 2 = file-system driver
        $svc = Get-CimInstance Win32_Service -Filter "Name='$name'" -ErrorAction SilentlyContinue
        $drv = Get-CimInstance Win32_SystemDriver -Filter "Name='$name'" -ErrorAction SilentlyContinue
        $conns = @()
        if ($svc -and $svc.ProcessId) {
            $conns = Get-NetTCPConnection -OwningProcess $svc.ProcessId -ErrorAction SilentlyContinue |
                Where-Object RemoteAddress -notin '0.0.0.0', '::', '127.0.0.1', '::1' |
                ForEach-Object { "$($_.RemoteAddress):$($_.RemotePort)" } | Select-Object -Unique
        }
        [pscustomobject]@{
            Name      = $name
            Product   = $Known[$name]
            Privilege = if ($kernel) { 'KERNEL' } else { 'user' }
            Start     = $p.Start
            Running   = [bool](($svc -and $svc.State -eq 'Running') -or ($drv -and $drv.State -eq 'Running'))
            Network   = if ($conns) { $conns -join ', ' } elseif ($kernel) { '(driver: not observable here)' } else { 'none now' }
            Image     = Resolve-Image $p.ImagePath
        }
    }
}

if (-not $found) { Write-Host 'No known kernel anti-cheat found.'; return }
$found | Format-Table Name, Product, Privilege, Start, Running, Network -AutoSize -Wrap
Write-Host 'Start: 0=boot 1=system 2=auto 3=manual 4=disabled'

if ($BlockNetwork) {
    foreach ($f in $found | Where-Object { $_.Privilege -eq 'user' -and $_.Image -like '*.exe' }) {
        if ((Test-Path $f.Image) -and $PSCmdlet.ShouldProcess($f.Image, 'Block outbound')) {
            New-NetFirewallRule -DisplayName "AntiSurveillance anti-cheat: $($f.Name)" -Group $FwGroup `
                -Direction Outbound -Action Block -Program $f.Image | Out-Null
            Write-Host "blocked outbound: $($f.Image)"
        }
    }
    Write-Host 'Kernel drivers are not firewalled by this; use -Disable for those. Undo: -UnblockNetwork'
}

if ($Disable) {
    Protect-StateDir $StateDir
    $prev = @()
    # (...) makes PowerShell 5.1 enumerate the JSON array before filtering
    if (Test-Path $Backup) { $prev = @((Get-Content $Backup -Raw | ConvertFrom-Json) | Where-Object { Test-Entry $_ }) }
    foreach ($f in $found | Where-Object Start -ne 4) {
        if ($PSCmdlet.ShouldProcess($f.Name, 'Set Start=4 (disabled)')) {
            if (-not ($prev | Where-Object name -eq $f.Name)) {
                $prev += [pscustomobject]@{ name = $f.Name; start = $f.Start }
            }
            Stop-Service $f.Name -Force -ErrorAction SilentlyContinue
            Set-ItemProperty "$RegRoot\$($f.Name)" -Name Start -Value 4 -Type DWord
        }
    }
    $prev | ConvertTo-Json -Depth 3 | Set-Content -Encoding UTF8 $Backup
    Write-Host 'Disabled. Reboot so boot-start drivers stop loading. Undo: -Restore'
}
