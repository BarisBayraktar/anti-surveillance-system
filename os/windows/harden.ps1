# SPDX-License-Identifier: GPL-3.0-or-later
<#
.SYNOPSIS
  Reduce Windows 10/11 telemetry, advertising and AI data collection.

.DESCRIPTION
  Every value is backed up to %ProgramData%\AntiSurveillance\backup.json before
  it is changed, and -Undo puts it all back. Windows Update, Defender and the
  Store keep working.

  Notes:
  - AllowTelemetry=0 ("Security") is only honoured on Enterprise/Education.
    Home/Pro clamp it to "Required" (1), which is the minimum they allow.
  - -Hosts edits the hosts file. Defender flags that as
    "SettingsModifier:Win32/HostsFileHijack"; that warning is about this edit.
    DNS-level blocking (Portmaster / NextDNS / AdGuard Home) is more reliable.

.EXAMPLE
  .\harden.ps1 -WhatIf        # show what would change
  .\harden.ps1                # apply
  .\harden.ps1 -Hosts         # apply + hosts-file block
  .\harden.ps1 -Undo          # restore everything from the backup
#>
[CmdletBinding(SupportsShouldProcess)]
param([switch]$Undo, [switch]$Hosts)

$ErrorActionPreference = 'Stop'
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
        ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run this from an elevated PowerShell (Run as administrator).'
}

$StateDir = Join-Path $env:ProgramData 'AntiSurveillance'
$Backup = Join-Path $StateDir 'backup.json'
$HostsFile = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'
$Marker = '# >>> anti-surveillance-system'
$MarkerEnd = '# <<< anti-surveillance-system'
$FwGroup = 'AntiSurveillance'

# Path, Name, Value (all DWORD)
$Registry = @(
    # Diagnostic data
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection', 'AllowTelemetry', 0)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection', 'DoNotShowFeedbackNotifications', 1)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection', 'AllowDeviceNameInTelemetry', 0)
    @('HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows', 'CEIPEnable', 0)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat', 'AITEnable', 0)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat', 'DisableInventory', 1)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting', 'Disabled', 1)
    # Advertising ID, tailored experiences, consumer "suggestions"
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo', 'DisabledByGroupPolicy', 1)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent', 'DisableWindowsConsumerFeatures', 1)
    @('HKCU:\Software\Policies\Microsoft\Windows\CloudContent', 'DisableTailoredExperiencesWithDiagnosticData', 1)
    # Activity history / timeline
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System', 'EnableActivityFeed', 0)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System', 'PublishUserActivities', 0)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System', 'UploadUserActivities', 0)
    # Web/Bing results in Start search, Cortana
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search', 'AllowCortana', 0)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search', 'DisableWebSearch', 1)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search', 'ConnectedSearchUseWeb', 0)
    @('HKCU:\Software\Policies\Microsoft\Windows\Explorer', 'DisableSearchBoxSuggestions', 1)
    # Inking/typing personalisation
    @('HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization', 'AllowInputPersonalization', 0)
    # Recall and Copilot
    @('HKCU:\Software\Policies\Microsoft\Windows\WindowsAI', 'DisableAIDataAnalysis', 1)
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI', 'AllowRecallEnablement', 0)
    @('HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot', 'TurnOffWindowsCopilot', 1)
)

$Services = @('DiagTrack', 'dmwappushservice')

$Tasks = @(
    '\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser'
    '\Microsoft\Windows\Application Experience\ProgramDataUpdater'
    '\Microsoft\Windows\Customer Experience Improvement Program\Consolidator'
    '\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip'
    '\Microsoft\Windows\Autochk\Proxy'
    '\Microsoft\Windows\Feedback\Siuf\DmClient'
    '\Microsoft\Windows\Feedback\Siuf\DmClientOnScenarioDownload'
)

$FirewallPrograms = @(
    "$env:SystemRoot\System32\CompatTelRunner.exe"
    "$env:SystemRoot\System32\DeviceCensus.exe"
)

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

function Split-Task($t) { $i = $t.LastIndexOf('\'); @($t.Substring(0, $i + 1), $t.Substring($i + 1)) }

function Apply {
    Protect-StateDir $StateDir
    if (Test-Path $Backup) {
        Write-Warning "Backup already exists at $Backup - keeping the original, not overwriting it."
        $state = Get-Content $Backup -Raw | ConvertFrom-Json
    } else {
        $state = [ordered]@{ registry = @(); services = @(); tasks = @() }
        foreach ($r in $Registry) {
            $cur = (Get-ItemProperty -Path $r[0] -Name $r[1] -ErrorAction SilentlyContinue).($r[1])
            $state.registry += , @{ path = $r[0]; name = $r[1]; value = $cur }
        }
        foreach ($s in $Services) {
            $svc = Get-Service $s -ErrorAction SilentlyContinue
            if ($svc) { $state.services += , @{ name = $s; start = "$($svc.StartType)" } }
        }
        foreach ($t in $Tasks) {
            $p, $n = Split-Task $t
            $task = Get-ScheduledTask -TaskPath $p -TaskName $n -ErrorAction SilentlyContinue
            if ($task) { $state.tasks += , @{ task = $t; state = "$($task.State)" } }
        }
        if ($PSCmdlet.ShouldProcess($Backup, 'Write backup')) {
            $state | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 $Backup
        }
    }

    foreach ($r in $Registry) {
        if ($PSCmdlet.ShouldProcess("$($r[0])\$($r[1])", "Set to $($r[2])")) {
            New-Item -Path $r[0] -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $r[0] -Name $r[1] -Value $r[2] -Type DWord
        }
    }
    foreach ($s in $Services) {
        if ((Get-Service $s -ErrorAction SilentlyContinue) -and
            $PSCmdlet.ShouldProcess($s, 'Stop and disable service')) {
            Stop-Service $s -Force -ErrorAction SilentlyContinue
            Set-Service $s -StartupType Disabled
        }
    }
    foreach ($t in $Tasks) {
        $p, $n = Split-Task $t
        if ((Get-ScheduledTask -TaskPath $p -TaskName $n -ErrorAction SilentlyContinue) -and
            $PSCmdlet.ShouldProcess($t, 'Disable scheduled task')) {
            Disable-ScheduledTask -TaskPath $p -TaskName $n | Out-Null
        }
    }
    foreach ($exe in $FirewallPrograms) {
        if ((Test-Path $exe) -and $PSCmdlet.ShouldProcess($exe, 'Block outbound')) {
            New-NetFirewallRule -DisplayName "AntiSurveillance: $(Split-Path $exe -Leaf)" `
                -Group $FwGroup -Direction Outbound -Action Block -Program $exe | Out-Null
        }
    }
    if ($Hosts) { Set-HostsBlock }
    Write-Host 'Done. Reboot for every change to take effect. Undo with: .\harden.ps1 -Undo'
}

function Set-HostsBlock {
    $list = Join-Path $PSScriptRoot '..\..\dist\lists\windows-telemetry.hosts'
    if (-not (Test-Path $list)) { throw "Missing $list - run: python3 tools/build.py" }
    $body = Get-Content $list | Where-Object { $_ -and -not $_.StartsWith('#') }
    Remove-HostsBlock
    if ($PSCmdlet.ShouldProcess($HostsFile, 'Append telemetry block')) {
        Add-Content -Path $HostsFile -Value (@('', $Marker) + $body + $MarkerEnd)
        ipconfig /flushdns | Out-Null
    }
}

function Remove-HostsBlock {
    $lines = Get-Content $HostsFile
    $out = @(); $skip = $false
    foreach ($l in $lines) {
        if ($l -eq $Marker) { $skip = $true; continue }
        if ($l -eq $MarkerEnd) { $skip = $false; continue }
        if (-not $skip) { $out += $l }
    }
    if ($out.Count -ne $lines.Count -and $PSCmdlet.ShouldProcess($HostsFile, 'Remove telemetry block')) {
        Set-Content -Path $HostsFile -Value $out
    }
}

function Restore {
    if (-not (Test-Path $Backup)) { throw "No backup at $Backup - nothing to undo." }
    Protect-StateDir $StateDir
    $state = Get-Content $Backup -Raw | ConvertFrom-Json
    # Only restore what this script changes: the backup is data, not a command list.
    $allowedReg = $Registry | ForEach-Object { "$($_[0])|$($_[1])" }
    $allowedStart = 'Automatic', 'AutomaticDelayedStart', 'Manual', 'Disabled'
    foreach ($r in $state.registry) {
        if ($allowedReg -notcontains "$($r.path)|$($r.name)" -or
            ($null -ne $r.value -and "$($r.value)" -notmatch '^\d{1,10}$')) {
            Write-Warning "Skipping unexpected backup entry: $($r.path)\$($r.name) = $($r.value)"; continue
        }
        if (-not $PSCmdlet.ShouldProcess("$($r.path)\$($r.name)", 'Restore')) { continue }
        if ($null -eq $r.value) {
            Remove-ItemProperty -Path $r.path -Name $r.name -ErrorAction SilentlyContinue
        } else {
            Set-ItemProperty -Path $r.path -Name $r.name -Value $r.value -Type DWord
        }
    }
    foreach ($s in $state.services) {
        if ($Services -notcontains $s.name -or $allowedStart -notcontains $s.start) {
            Write-Warning "Skipping unexpected backup entry: service $($s.name) = $($s.start)"; continue
        }
        if ($PSCmdlet.ShouldProcess($s.name, "Restore startup type $($s.start)")) {
            Set-Service $s.name -StartupType $s.start
        }
    }
    foreach ($t in $state.tasks) {
        if ($Tasks -notcontains $t.task) { Write-Warning "Skipping unexpected backup entry: task $($t.task)"; continue }
        $p, $n = Split-Task $t.task
        if ($t.state -ne 'Disabled' -and $PSCmdlet.ShouldProcess($t.task, 'Re-enable')) {
            Enable-ScheduledTask -TaskPath $p -TaskName $n | Out-Null
        }
    }
    if ($PSCmdlet.ShouldProcess($FwGroup, 'Remove firewall rules')) {
        Get-NetFirewallRule -Group $FwGroup -ErrorAction SilentlyContinue | Remove-NetFirewallRule
    }
    Remove-HostsBlock
    if ($PSCmdlet.ShouldProcess($Backup, 'Delete backup')) { Remove-Item $Backup }
    Write-Host 'Restored. Reboot to finish.'
}

if ($Undo) { Restore } else { Apply }
