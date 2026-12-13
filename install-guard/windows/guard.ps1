# SPDX-License-Identifier: GPL-3.0-or-later
<#
  Install guard watcher for Windows. Started at logon by install.ps1, with
  admin rights in the user's own session so it can show a dialog.

  For every new process it checks:
    1. Is it an installer? (*.msi via msiexec, or an exe whose name contains
       setup/install, launched from Downloads or Desktop)
    2. Is it signed by, or named after, a vendor in alternatives.json?
  If both are true it SUSPENDS the installer, shows the warning plus
  alternatives, then resumes it (Yes) or terminates it (No).
#>
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Catalog = Get-Content (Join-Path $Here 'alternatives.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$Log = Join-Path $Here 'guard.log'
Add-Type -AssemblyName System.Windows.Forms

Add-Type -Namespace ASS -Name Proc -MemberDefinition @'
[DllImport("ntdll.dll")] public static extern int NtSuspendProcess(IntPtr h);
[DllImport("ntdll.dll")] public static extern int NtResumeProcess(IntPtr h);
[DllImport("kernel32.dll")] public static extern IntPtr OpenProcess(uint access, bool inherit, int pid);
[DllImport("kernel32.dll")] public static extern bool CloseHandle(IntPtr h);
'@
$PROCESS_SUSPEND_RESUME = 0x0800

$WatchDirs = @(
    (Join-Path $env:USERPROFILE 'Downloads'),
    (Join-Path $env:USERPROFILE 'Desktop')
) | ForEach-Object { $_.ToLowerInvariant() }

function Get-InstallerPath($proc) {
    $exe = $proc.ExecutablePath
    $cmd = $proc.CommandLine
    if (-not $exe) { return $null }
    if ((Split-Path $exe -Leaf) -ieq 'msiexec.exe' -and $cmd -match '"?([^"]+\.msi)"?') {
        $msi = $Matches[1]
        if (Test-Path $msi) { return $msi }
        return $null
    }
    $low = $exe.ToLowerInvariant()
    $inWatched = $WatchDirs | Where-Object { $low.StartsWith($_) }
    if ($inWatched -and (Split-Path $low -Leaf) -match 'setup|install') { return $exe }
    return $null
}

function Find-Vendor($path) {
    $sig = Get-AuthenticodeSignature -FilePath $path -ErrorAction SilentlyContinue
    $subject = if ($sig.SignerCertificate) { $sig.SignerCertificate.Subject } else { '' }
    $name = [IO.Path]::GetFileNameWithoutExtension($path)
    $product = (Get-Item $path -ErrorAction SilentlyContinue).VersionInfo.ProductName
    foreach ($v in $Catalog.vendors) {
        if ($subject -and $subject -match $v.signer) { return $v }
        foreach ($app in $v.apps) {
            $re = '(?i)(^|[^a-z])' + [regex]::Escape($app)
            if ($name -match $re -or ($product -and $product -match $re)) { return $v }
        }
    }
    return $null
}

function Show-Warning($vendor, $path) {
    $g = $Catalog.guard
    $msg = if ($g.style -eq 'forceful') { $g.forceful_message } else { $g.factual_message }
    $lines = @($msg, '', "$(Split-Path $path -Leaf)  ($($vendor.name))", '')
    foreach ($f in $vendor.flags) { $lines += "  [!] $($g.flags.$f)" }
    $lines += '', 'Alternatives:'
    foreach ($cid in $vendor.categories) {
        $c = $Catalog.categories | Where-Object id -eq $cid
        $lines += "  $($c.name):"
        # A vendor's "suggest" list picks the alternatives shown first.
        $picks = @($c.alternatives | Where-Object { $vendor.suggest -contains $_.name })
        $picks += @($c.alternatives | Where-Object { $vendor.suggest -notcontains $_.name })
        foreach ($a in $picks | Select-Object -First 3) {
            $lines += "      $($a.name)   $($a.license) ($($a.class))"
        }
    }
    $lines += '', 'Full list: catalog/ALTERNATIVES.md', '', 'Yes = install anyway    No = cancel install'
    $r = [System.Windows.Forms.MessageBox]::Show(($lines -join "`n"),
        $g.title, 'YesNo', 'Warning', 'Button2',
        [System.Windows.Forms.MessageBoxOptions]::DefaultDesktopOnly)
    return $r -eq 'Yes'
}

function Write-Log($msg) { Add-Content $Log "$(Get-Date -Format s) $msg" }

Register-CimIndicationEvent -ClassName Win32_ProcessStartTrace -SourceIdentifier ASSGuard | Out-Null
Write-Log 'guard started'
while ($true) {
    $e = Wait-Event -SourceIdentifier ASSGuard
    Remove-Event -EventIdentifier $e.EventIdentifier
    $procId = [int]$e.SourceEventArgs.NewEvent.ProcessID
    try {
        $proc = Get-CimInstance Win32_Process -Filter "ProcessId=$procId" -ErrorAction Stop
        $path = Get-InstallerPath $proc
        if (-not $path) { continue }
        $vendor = Find-Vendor $path
        if (-not $vendor) { continue }

        $h = [ASS.Proc]::OpenProcess($PROCESS_SUSPEND_RESUME, $false, $procId)
        if ($h -ne [IntPtr]::Zero) { [ASS.Proc]::NtSuspendProcess($h) | Out-Null }
        $ok = Show-Warning $vendor $path
        if ($ok) {
            if ($h -ne [IntPtr]::Zero) { [ASS.Proc]::NtResumeProcess($h) | Out-Null }
            Write-Log "allowed  $($vendor.name)  $path"
        } else {
            Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
            Write-Log "blocked  $($vendor.name)  $path"
        }
        if ($h -ne [IntPtr]::Zero) { [ASS.Proc]::CloseHandle($h) | Out-Null }
    } catch {
        Write-Log "error pid=${procId}: $_"
    }
}
