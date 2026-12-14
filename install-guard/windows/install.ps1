# SPDX-License-Identifier: GPL-3.0-or-later
# Install (or -Uninstall) the install guard for the current user.
# Run from an elevated PowerShell:  .\install.ps1   /   .\install.ps1 -Uninstall
param([switch]$Uninstall)
$ErrorActionPreference = 'Stop'
$Dest = Join-Path $env:ProgramData 'AntiSurveillance\install-guard'
$TaskName = 'AntiSurveillance Install Guard'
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

if ($Uninstall) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
        Where-Object CommandLine -like '*install-guard\guard.ps1*' |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
    Remove-Item $Dest -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host 'Install guard removed.'
    return
}

# guard.ps1 runs elevated at every logon: nobody but admins may write it.
Protect-StateDir (Split-Path $Dest -Parent)
New-Item -ItemType Directory -Force -Path $Dest | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'guard.ps1') $Dest -Force
Copy-Item (Join-Path $PSScriptRoot '..\..\catalog\alternatives.json') $Dest -Force

$user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$Dest\guard.ps1`""
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $user
# Interactive + Highest: runs elevated in the user's own session, so the dialog is visible.
$principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit 0 -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 1) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger `
    -Principal $principal -Settings $settings -Force | Out-Null
Start-ScheduledTask -TaskName $TaskName
Write-Host "Install guard running. Log: $Dest\guard.log"
