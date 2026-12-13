# SPDX-License-Identifier: GPL-3.0-or-later
# Install (or -Uninstall) the install guard for the current user.
# Run from an elevated PowerShell:  .\install.ps1   /   .\install.ps1 -Uninstall
param([switch]$Uninstall)
$ErrorActionPreference = 'Stop'
$Dest = Join-Path $env:ProgramData 'AntiSurveillance\install-guard'
$TaskName = 'AntiSurveillance Install Guard'

if ($Uninstall) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
        Where-Object CommandLine -like '*install-guard\guard.ps1*' |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
    Remove-Item $Dest -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host 'Install guard removed.'
    return
}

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
