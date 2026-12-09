<#
.SYNOPSIS
    100% Read-Only, Privacy-Safe Whole-PC Audit Script for AI Optimization Agents.
.DESCRIPTION
    Collects hardware, BIOS, RAM/EXPO, GPU P-state/ReBAR, displays, power plan,
    storage/TRIM, drivers, network properties, startup/StartupApproved, top
    processes, known stutter/heat culprits, and 30-day critical Event Logs.
    Makes ZERO changes to Windows. Redacts username, computer name, and IPs so
    the output can be safely pasted into ChatGPT, Claude, Gemini, or local agents.
    Compatible with Windows PowerShell 5.1 (no Admin required).
.PARAMETER CopyToClipboard
    Copies the redacted audit report directly to the Windows clipboard.
.PARAMETER SaveFile
    Saves the redacted report to .\audit-report.txt (ignored by .gitignore).
.PARAMETER NoPause
    Skips the final "Press Enter to close" prompt (useful for CLI/agent runs).
#>
[CmdletBinding()]
param(
    [switch]$CopyToClipboard,
    [switch]$SaveFile,
    [switch]$NoPause
)

$ErrorActionPreference = 'SilentlyContinue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

function Protect-Privacy {
    param([string]$Text)
    if ([string]::IsNullOrEmpty($Text)) { return $Text }
    $out = $Text
    if ($env:USERNAME) {
        $out = [regex]::Replace($out, [regex]::Escape($env:USERNAME), '<USER>', 'IgnoreCase')
    }
    if ($env:COMPUTERNAME) {
        $out = [regex]::Replace($out, [regex]::Escape($env:COMPUTERNAME), '<PC>', 'IgnoreCase')
    }
    # Redact IPv4 addresses (keep well-known public DNS like 1.1.1.1 / 8.8.8.8 / 9.9.9.9)
    $out = [regex]::Replace($out, '\b(?!1\.1\.1\.1\b|1\.0\.0\.1\b|8\.8\.8\.8\b|8\.8\.4\.4\b|9\.9\.9\.9\b)(?:\d{1,3}\.){3}\d{1,3}\b', '<IP>')
    return $out
}

$sb = New-Object System.Text.StringBuilder
function Add-Line {
    param([string]$Text = '')
    [void]$sb.AppendLine((Protect-Privacy $Text))
}

function Add-Section {
    param([string]$Title)
    Add-Line ""
    Add-Line "=== $Title ==="
}

Add-Line "# AI PC Optimizer — 100% Read-Only Whole-PC Audit"
Add-Line ("Generated: {0} | Elevated: {1}" -f (Get-Date).ToString('yyyy-MM-dd HH:mm'), ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))

# 1. Hardware, Form Factor & Firmware
Add-Section "1. HARDWARE, FORM FACTOR & FIRMWARE"
$cs   = Get-CimInstance Win32_ComputerSystem
$os   = Get-CimInstance Win32_OperatingSystem
$bios = Get-CimInstance Win32_BIOS
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$bat  = Get-CimInstance Win32_Battery
$formFactor = if ($bat) { "Laptop (Battery present, Charge: $($bat.EstimatedChargeRemaining)%, Status: $($bat.BatteryStatus))" } else { "Desktop (No battery)" }

Add-Line ("FormFactor : {0}" -f $formFactor)
Add-Line ("Board/Model: {0} | {1}" -f $cs.Manufacturer, $cs.Model)
Add-Line ("BIOS       : {0} (Released: {1})" -f $bios.SMBIOSBIOSVersion, $bios.ReleaseDate)
Add-Line ("OS         : {0} | Build {1}" -f $os.Caption, $os.Version)
Add-Line ("CPU        : {0} ({1}C/{2}T | Current {3} MHz / Max {4} MHz | Load {5}%)" -f $cpu.Name.Trim(), $cpu.NumberOfCores, $cpu.NumberOfLogicalProcessors, $cpu.CurrentClockSpeed, $cpu.MaxClockSpeed, $cpu.LoadPercentage)
Add-Line ("LastBoot   : {0}" -f $os.LastBootUpTime)

# 2. Memory & Virtual Memory
Add-Section "2. MEMORY & PAGEFILE"
$totalRamGB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
Add-Line ("TotalUsableRAM : {0} GB | AutoPagefile: {1}" -f $totalRamGB, $cs.AutomaticManagedPagefile)
$dimms = Get-CimInstance Win32_PhysicalMemory
foreach ($d in $dimms) {
    $gb = [math]::Round($d.Capacity / 1GB)
    Add-Line ("DIMM: Bank={0} | Slot={1} | {2} {3} | {4} GB | Speed={5} MT/s (Configured={6} MT/s)" -f $d.BankLabel, $d.DeviceLocator, $d.Manufacturer, $d.PartNumber.Trim(), $gb, $d.Speed, $d.ConfiguredClockSpeed)
}

# 3. GPU Telemetry & Displays
Add-Section "3. GPU TELEMETRY & DISPLAYS"
$gpus = Get-CimInstance Win32_VideoController
foreach ($g in $gpus) {
    Add-Line ("GPU: {0} | Driver={1} ({2}) | Res={3}x{4} @ {5} Hz | Status={6}" -f $g.Name, $g.DriverVersion, $g.DriverDate, $g.CurrentHorizontalResolution, $g.CurrentVerticalResolution, $g.CurrentRefreshRate, $g.Status)
}
try {
    Add-Type -AssemblyName System.Windows.Forms
    foreach ($s in [System.Windows.Forms.Screen]::AllScreens) {
        Add-Line ("Screen: {0} | Primary={1} | Bounds={2}x{3}" -f $s.DeviceName, $s.Primary, $s.Bounds.Width, $s.Bounds.Height)
    }
} catch {}
if (Get-Command 'nvidia-smi' -ErrorAction SilentlyContinue) {
    $nv = (& nvidia-smi --query-gpu=name,pstate,temperature.gpu,fan.speed,power.draw,power.limit,clocks.gr,clocks.mem,utilization.gpu,pcie.link.gen.current,pcie.link.gen.max,pcie.link.width.current,pcie.link.width.max --format=csv,noheader 2>$null)
    foreach ($l in $nv) { Add-Line ("nvidia-smi: {0}" -f $l.Trim()) }
    $bar1 = (& nvidia-smi -q -d MEMORY 2>$null) | Select-String -Pattern 'BAR1 Memory Usage' -Context 0,2
    if ($bar1) { Add-Line ("BAR1/ReBAR: {0}" -f (($bar1 -join ' ') -replace '\s+', ' ').Trim()) }
    $nvProcs = (& nvidia-smi --query-compute-apps=process_name --format=csv,noheader 2>$null) | Select-Object -Unique
    if ($nvProcs) { Add-Line ("GPU Active Apps: {0}" -f (($nvProcs | ForEach-Object { Split-Path $_ -Leaf }) -join ', ')) }
}

# 4. Power & Thermals
Add-Section "4. POWER PLAN & FAST STARTUP"
Add-Line ("ActiveScheme: {0}" -f ((& powercfg /getactivescheme 2>$null) -join ' ').Trim())
$minCpu = (& powercfg /q SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 2>$null) | Select-String 'Current (AC|DC)'
foreach ($l in $minCpu) { Add-Line ("MinCPU  : {0}" -f $l.ToString().Trim()) }
$aspm = (& powercfg /q SCHEME_CURRENT SUB_PCIEXPRESS ASPM 2>$null) | Select-String 'Current (AC|DC)'
foreach ($l in $aspm) { Add-Line ("PCIeASPM: {0}" -f $l.ToString().Trim()) }
$fastStartup = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name HiberbootEnabled).HiberbootEnabled
Add-Line ("FastStartup(HiberbootEnabled): {0}" -f $fastStartup)

# 5. Windows Gaming, Security & Restore
Add-Section "5. WINDOWS GAMING, VBS & SYSTEM RESTORE"
$hags     = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -Name HwSchMode).HwSchMode
$gameMode = (Get-ItemProperty 'HKCU:\Software\Microsoft\GameBar' -Name AutoGameModeEnabled).AutoGameModeEnabled
$gameDvr  = (Get-ItemProperty 'HKCU:\System\GameConfigStore' -Name GameDVR_Enabled).GameDVR_Enabled
$mpo      = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' -Name OverlayTestMode).OverlayTestMode
$dg       = Get-CimInstance -Namespace root\Microsoft\Windows\DeviceGuard -ClassName Win32_DeviceGuard
$sr       = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
Add-Line ("GameMode={0} | GameDVR={1} | HAGS={2} | MPO_OverlayTestMode={3} | VBS_Status={4} | SysRestore_DisableSR={5}" -f $gameMode, $gameDvr, $hags, $mpo, $dg.VirtualizationBasedSecurityStatus, $sr.DisableSR)

# 6. Storage & Filesystem
Add-Section "6. STORAGE, FREE SPACE & NTFS/TRIM"
foreach ($d in (Get-PhysicalDisk)) {
    Add-Line ("Disk: {0} | {1} | {2} | Health={3} | {4} GB" -f $d.FriendlyName, $d.MediaType, $d.BusType, $d.HealthStatus, [math]::Round($d.Size / 1GB))
}
foreach ($v in (Get-Volume | Where-Object { $_.DriveLetter })) {
    $sz  = [math]::Round($v.Size / 1GB)
    $fr  = [math]::Round($v.SizeRemaining / 1GB)
    $pct = if ($v.Size -gt 0) { [math]::Round(100 * $v.SizeRemaining / $v.Size, 1) } else { 0 }
    Add-Line ("Vol {0}: Size={1} GB | Free={2} GB ({3}%)" -f $v.DriveLetter, $sz, $fr, $pct)
}
$trim = (& fsutil behavior query DisableDeleteNotify 2>$null) | Select-String 'NTFS'
$la   = (& fsutil behavior query DisableLastAccess 2>$null)
$s83  = (& fsutil behavior query Disable8dot3 2>$null)
Add-Line ("TRIM: {0}" -f ($trim -join ' ').Trim())
Add-Line ("NTFS: {0} | {1}" -f ($la -join ' ').Trim(), ($s83 -join ' ').Trim())

# 7. Drivers, Network & Audio
Add-Section "7. CHIPSET, NETWORK & AUDIO"
$chipset = Get-CimInstance Win32_PnPSignedDriver |
    Where-Object { $_.DeviceName -match '(AMD.*(GPIO|PSP|PPM|3D V-Cache|SMBus|I2C))|(Intel.*(Chipset|Management Engine|Serial IO))' } |
    Select-Object -Unique DeviceName, DriverVersion, DriverDate | Sort-Object DeviceName
foreach ($c in $chipset) {
    Add-Line ("Chipset: {0} | v{1} ({2})" -f $c.DeviceName, $c.DriverVersion, $c.DriverDate)
}
foreach ($nic in (Get-NetAdapter | Where-Object { $_.Status -eq 'Up' })) {
    Add-Line ("NIC Up: {0} ({1}) | Link={2}" -f $nic.Name, $nic.InterfaceDescription, $nic.LinkSpeed)
    $props = Get-NetAdapterAdvancedProperty -Name $nic.Name |
        Where-Object { $_.DisplayName -match 'Energy|Green|Power|Interrupt|Flow|EEE|Roaming|Preferred Band|MIMO' }
    foreach ($p in $props) {
        Add-Line ("  NIC Prop: {0} = {1}" -f $p.DisplayName, $p.DisplayValue)
    }
}
# Privacy-safe Wi-Fi radio & signal telemetry (excludes SSID, BSSID/MAC, Profile)
$wlan = (& netsh wlan show interfaces 2>$null)
if ($wlan -and ($wlan -match 'State\s*:\s*connected|État\s*:\s*connect')) {
    $wlanSafe = $wlan | Where-Object {
        $_ -match '^\s*(State|État|Radio type|Type de radio|Band|Bande|Channel|Canal|Receive rate|Taux de réception|Transmit rate|Taux de transmission|Signal)\s*:'
    }
    if ($wlanSafe) {
        Add-Line "Wi-Fi Radio (privacy-safe, SSID/MAC omitted):"
        foreach ($wl in $wlanSafe) { Add-Line ("  {0}" -f $wl.Trim()) }
    }
    $wifiPwr = (& powercfg /q SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 2>$null) | Select-String 'Current (AC|DC)'
    foreach ($wp in $wifiPwr) { Add-Line ("  Wi-Fi PowerSaving: {0}" -f $wp.ToString().Trim()) }
}
$audio = Get-CimInstance Win32_PnPSignedDriver |
    Where-Object { $_.DeviceClass -eq 'MEDIA' -and $_.DeviceName -notmatch 'Streaming' } |
    Select-Object -First 10 DeviceName, DriverVersion, DriverDate
foreach ($a in $audio) {
    Add-Line ("Audio: {0} | v{1}" -f $a.DeviceName, $a.DriverVersion)
}

# 8. Startup, Processes & Known Culprits
Add-Section "8. STARTUP, TOP PROCESSES & KNOWN CULPRITS"
$approved = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
foreach ($rk in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run')) {
    $item = Get-ItemProperty $rk
    if ($item) {
        $item.PSObject.Properties | Where-Object { $_.Name -notmatch '^PS(Path|ParentPath|ChildName|Drive|Provider)$' } | ForEach-Object {
            $state = 'Enabled'
            if ($rk -like 'HKCU:*' -and $approved -and ($approved.PSObject.Properties.Name -contains $_.Name)) {
                $b = $approved.($_.Name)
                if ($b -and $b[0] -eq 3) { $state = 'Disabled(StartupApproved)' }
            }
            Add-Line ("Startup [{0}] ({1}): {2} -> {3}" -f ($rk.Split('\')[0]), $state, $_.Name, $_.Value)
        }
    }
}
$topCpu = Get-Process | Sort-Object CPU -Descending | Select-Object -First 10
Add-Line "Top CPU-time processes:"
foreach ($p in $topCpu) {
    Add-Line ("  {0} | RAM={1} MB | CPU={2} s" -f $p.ProcessName, [math]::Round($p.WorkingSet64 / 1MB), [math]::Round($p.CPU, 1))
}
$culprits = Get-Process | Where-Object {
    $_.ProcessName -match 'icue|corsair|afterburner|rtss|rivatuner|broadcast|discord|obs|overwolf|razer|ghub|lghub|steelseries|gcc|gigabyte|aorus|wallpaper|hwinfo|armoury|vgtray|medal|outplayed|openrgb|signalrgb|fancontrol'
} | Group-Object ProcessName | Sort-Object Name
if ($culprits) {
    Add-Line ("Notable active tools/overlays: {0}" -f (($culprits | ForEach-Object { $_.Name }) -join ', '))
}
$abProfile = 'C:\Program Files (x86)\MSI Afterburner\Profiles\MSIAfterburner.cfg'
if (Test-Path $abProfile) {
    $fan = (Select-String -Path $abProfile -Pattern '^SwAutoFanControl=' | Select-Object -First 1).Line
    $src = (Select-String -Path $abProfile -Pattern '^Sources=' | Select-Object -First 1).Line
    $powerOn = ($src -match '\+Power\b|\+Power percent')
    Add-Line ("MSI Afterburner Profile: {0} | PowerPollingEnabled={1}" -f $fan, $powerOn)
}

# 9. System Stability (30-Day Critical / Error Events)
Add-Section "9. SYSTEM STABILITY (30-DAY CRITICAL/ERROR EVENTS)"
$events = Get-WinEvent -FilterHashtable @{ LogName = 'System'; Level = 1, 2; StartTime = (Get-Date).AddDays(-30) } -MaxEvents 200 |
    Where-Object { $_.ProviderName -notmatch 'DCOM' } |
    Group-Object ProviderName, Id |
    Sort-Object Count -Descending |
    Select-Object -First 12
if ($events) {
    foreach ($g in $events) {
        $sample = $g.Group | Select-Object -First 1
        $msg = ($sample.Message -replace '\r?\n', ' ')
        if ($msg.Length -gt 110) { $msg = $msg.Substring(0, 110) + '...' }
        Add-Line ("[{0}x] {1} (ID {2}, last {3:yyyy-MM-dd}): {4}" -f $g.Count, $sample.ProviderName, $sample.Id, $sample.TimeCreated, $msg)
    }
} else {
    Add-Line "No critical/error system events found (or insufficient privileges)."
}

$report = $sb.ToString()
Write-Output $report

if ($SaveFile) {
    $outPath = Join-Path (Get-Location) 'audit-report.txt'
    [System.IO.File]::WriteAllText($outPath, $report, [System.Text.UTF8Encoding]::new($true))
    Write-Host "`n[OK] Saved redacted report to: $outPath" -ForegroundColor Green
}
if ($CopyToClipboard) {
    try {
        Set-Clipboard -Value $report
        Write-Host "`n[OK] Redacted report copied to clipboard — paste it directly into your AI chat (Ctrl+V)." -ForegroundColor Green
    } catch {}
}

if (-not $NoPause -and $Host.Name -eq 'ConsoleHost' -and [Environment]::UserInteractive) {
    Write-Host ""
    Read-Host "Audit complete (100% read-only). Press Enter to close" | Out-Null
}
