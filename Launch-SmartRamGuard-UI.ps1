$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$port = 8765
$url = "http://127.0.0.1:$port"
$icoPath = Join-Path $root "assets\logo.ico"

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function Open-Dashboard {
    $edgePath = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
    if (Test-Path $edgePath) {
        Start-Process -FilePath $edgePath -ArgumentList "--app=$url", "--window-size=1220,820"
    } else {
        Start-Process $url
    }
}

Write-Host "Starting SmartRamGuard UI server at $url ..." -ForegroundColor Cyan
$serverProc = Start-Process -FilePath "python" -ArgumentList "`"$root\ui\server.py`"" -PassThru -WindowStyle Hidden

Start-Sleep -Milliseconds 900
Open-Dashboard

# System Tray Icon
$notifyIcon = New-Object System.Windows.Forms.NotifyIcon
if (Test-Path $icoPath) {
    $notifyIcon.Icon = New-Object System.Drawing.Icon($icoPath)
} else {
    $notifyIcon.Icon = [System.Drawing.SystemIcons]::Shield
}
$notifyIcon.Text = "SmartRamGuard"
$notifyIcon.Visible = $true

$contextMenu = New-Object System.Windows.Forms.ContextMenuStrip

$menuOpen = New-Object System.Windows.Forms.ToolStripMenuItem("Open Dashboard")
$menuOpen.Add_Click({ Open-Dashboard })

$menuToggleGuard = New-Object System.Windows.Forms.ToolStripMenuItem("Start / Stop Guard")
$menuToggleGuard.Add_Click({
    try {
        $status = Invoke-RestMethod -Uri "$url/api/status" -Method Get -TimeoutSec 3
        if ($status.guard_running) {
            Invoke-RestMethod -Uri "$url/api/guard/stop" -Method Post -TimeoutSec 3 | Out-Null
            $notifyIcon.ShowBalloonTip(2000, "SmartRamGuard", "Guardian stopped.", [System.Windows.Forms.ToolTipIcon]::Info)
        } else {
            Invoke-RestMethod -Uri "$url/api/guard/start" -Method Post -TimeoutSec 3 | Out-Null
            $notifyIcon.ShowBalloonTip(2000, "SmartRamGuard", "Guardian started.", [System.Windows.Forms.ToolTipIcon]::Info)
        }
    } catch {
        $notifyIcon.ShowBalloonTip(2000, "SmartRamGuard", "Could not reach UI server.", [System.Windows.Forms.ToolTipIcon]::Warning)
    }
})

$menuExit = New-Object System.Windows.Forms.ToolStripMenuItem("Exit")
$menuExit.Add_Click({
    try {
        Invoke-RestMethod -Uri "$url/api/guard/stop" -Method Post -TimeoutSec 2 | Out-Null
    } catch {}
    $notifyIcon.Visible = $false
    $notifyIcon.Dispose()
    if ($serverProc -and -not $serverProc.HasExited) {
        Stop-Process -Id $serverProc.Id -Force -ErrorAction SilentlyContinue
    }
    [System.Windows.Forms.Application]::Exit()
})

$contextMenu.Items.Add($menuOpen) | Out-Null
$contextMenu.Items.Add($menuToggleGuard) | Out-Null
$contextMenu.Items.Add("-") | Out-Null
$contextMenu.Items.Add($menuExit) | Out-Null

$notifyIcon.ContextMenuStrip = $contextMenu
$notifyIcon.Add_DoubleClick({ Open-Dashboard })

Write-Host "SmartRamGuard is running in the System Tray (Server PID: $($serverProc.Id))." -ForegroundColor Green
# Live Tray Tooltip Timer (updates every 5s)
$trayTimer = New-Object System.Windows.Forms.Timer
$trayTimer.Interval = 5000
$updateTooltip = {
    try {
        $s = Invoke-RestMethod -Uri "$url/api/status" -Method Get -TimeoutSec 2
        $pct = [math]::Round($s.memory.percent, 0)
        $used = [math]::Round($s.memory.used_gb, 1)
        $total = [math]::Round($s.memory.total_gb, 0)
        $guardState = if ($s.guard_running) { "ON" } else { "OFF" }
        $tip = "SmartRamGuard | RAM: $pct% ($used/$total GB) | Guard: $guardState"
        if ($tip.Length -gt 63) { $tip = $tip.Substring(0, 63) }
        $notifyIcon.Text = $tip
    } catch {
        $notifyIcon.Text = "SmartRamGuard | Status: Offline"
    }
}
$trayTimer.Add_Tick($updateTooltip)
& $updateTooltip
$trayTimer.Start()

[System.Windows.Forms.Application]::Run()
