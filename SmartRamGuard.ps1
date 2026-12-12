<#
.SYNOPSIS
    SmartRamGuard - Intelligent Windows RAM Guard & AI Process Monitor
.DESCRIPTION
    Monitors system RAM usage continuously with High Priority:
    - Keeps RAM under SoftLimitPercent (default 90%) by trimming working sets and closing bloatware.
    - At EmergencyLimitPercent (default 97%), triggers the Rescue Button: kills the heaviest non-protected process (e.g. Chrome) and sends a Windows notification.
    - Periodically queries Google AI Studio (Gemini API) to analyze active processes and optionally close unnecessary ones (AiAutoKillEnabled).
    - Protects AI models/agents and critical Windows system processes at all times.
#>

[CmdletBinding()]
param(
    [switch]$RunOnce,
    [switch]$DryRun,
    [switch]$TestAi,
    [switch]$InstallStartup,
    [switch]$UninstallStartup,
    [string]$ConfigPath = (Join-Path $PSScriptRoot "config.json")
)

$ErrorActionPreference = "Continue"

#region Helper: Priority & Admin
function Set-HighPriority {
    try {
        $proc = [System.Diagnostics.Process]::GetCurrentProcess()
        $proc.PriorityClass = [System.Diagnostics.ProcessPriorityClass]::High
    } catch {
        Write-GuardLog "Could not set High Priority: $($_.Exception.Message)" "WARN"
    }
}

function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
#endregion

#region Helper: Config & Logging
function Get-GuardConfig {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        throw "Config file not found at: $Path"
    }
    $raw = Get-Content -Path $Path -Raw -Encoding UTF8
    return $raw | ConvertFrom-Json
}

function Write-GuardLog {
    param(
        [string]$Message,
        [ValidateSet("INFO", "WARN", "ERROR", "RESCUE", "AI")]
        [string]$Level = "INFO"
    )
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    $line = "[$timestamp] [$Level] $Message"
    Write-Host $line

    if ($script:ResolvedLogPath) {
        try {
            $logDir = Split-Path $script:ResolvedLogPath -Parent
            if (-not (Test-Path $logDir)) {
                New-Item -ItemType Directory -Path $logDir -Force | Out-Null
            }
            if (Test-Path $script:ResolvedLogPath) {
                $sizeMB = (Get-Item $script:ResolvedLogPath).Length / 1MB
                $maxMB = if ($script:Config.MaxLogSizeMB) { $script:Config.MaxLogSizeMB } else { 5 }
                if ($sizeMB -ge $maxMB) {
                    $backup = "$($script:ResolvedLogPath).old"
                    Move-Item -Path $script:ResolvedLogPath -Destination $backup -Force
                }
            }
            Add-Content -Path $script:ResolvedLogPath -Value $line -Encoding UTF8
        } catch {
            # Ignore log write errors to keep guard running
        }
    }
}
#endregion

#region Helper: Notifications
function Send-GuardNotification {
    param(
        [string]$Title,
        [string]$Message
    )
    if (-not $script:Config.EnableNotifications) { return }
    if ($DryRun) {
        Write-GuardLog "[DryRun Notification] $Title - $Message" "INFO"
        return
    }

    try {
        [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
        [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null

        $escapedTitle = [System.Security.SecurityElement]::Escape($Title)
        $escapedMsg = [System.Security.SecurityElement]::Escape($Message)

        $template = @"
<toast>
  <visual>
    <binding template="ToastGeneric">
      <text>$escapedTitle</text>
      <text>$escapedMsg</text>
    </binding>
  </visual>
</toast>
"@
        $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
        $xml.LoadXml($template)
        $toast = [Windows.UI.Notifications.ToastNotification]::new($xml)
        $appId = "{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe"
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show($toast)
    } catch {
        # Fallback to BalloonTip if Toast fails
        try {
            Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
            $notify = New-Object System.Windows.Forms.NotifyIcon
            $notify.Icon = [System.Drawing.SystemIcons]::Warning
            $notify.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Warning
            $notify.BalloonTipTitle = $Title
            $notify.BalloonTipText = $Message
            $notify.Visible = $true
            $notify.ShowBalloonTip(6000)
            Start-Sleep -Milliseconds 500
            $notify.Dispose()
        } catch {
            Write-GuardLog "Notification failed: $($_.Exception.Message)" "WARN"
        }
    }
}
#endregion

#region Helper: Memory & Process Management
if (-not ([System.Management.Automation.PSTypeName]'SmartRamGuard.MemoryApi').Type) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
namespace SmartRamGuard {
    public static class MemoryApi {
        [DllImport("psapi.dll", SetLastError = true)]
        public static extern bool EmptyWorkingSet(IntPtr hProcess);
    }
}
"@ -ErrorAction SilentlyContinue
}

function Get-RamStatus {
    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    $totalKB = [double]$os.TotalVisibleMemorySize
    $freeKB = [double]$os.FreePhysicalMemory
    $usedKB = $totalKB - $freeKB
    $usedPercent = [math]::Round(($usedKB / $totalKB) * 100, 2)
    return [PSCustomObject]@{
        TotalGB     = [math]::Round($totalKB / 1MB, 2)
        FreeGB      = [math]::Round($freeKB / 1MB, 2)
        UsedGB      = [math]::Round($usedKB / 1MB, 2)
        UsedPercent = $usedPercent
    }
}

function Test-IsProtectedProcess {
    param(
        [string]$ProcessName,
        [int]$ProcessId
    )
    if ($ProcessId -eq $PID -or $ProcessId -le 4) { return $true }

    $nameLower = $ProcessName.ToLowerInvariant()
    foreach ($p in $script:Config.ProtectedProcesses) {
        $pLower = $p.ToLowerInvariant()
        if ($nameLower -eq $pLower -or ($pLower.Length -ge 5 -and $nameLower -like "*$pLower*")) {
            return $true
        }
    }
    foreach ($s in $script:Config.SystemCriticalProcesses) {
        if ($nameLower -eq $s.ToLowerInvariant()) {
            return $true
        }
    }
    return $false
}

function Invoke-WorkingSetTrim {
    if (-not $script:Config.EnableWorkingSetTrim) { return 0 }
    $trimmedCount = 0
    $processes = Get-Process -ErrorAction SilentlyContinue
    foreach ($proc in $processes) {
        if (Test-IsProtectedProcess -ProcessName $proc.ProcessName -ProcessId $proc.Id) {
            continue
        }
        try {
            if ($proc.Handle -ne [IntPtr]::Zero) {
                if (-not $DryRun) {
                    [SmartRamGuard.MemoryApi]::EmptyWorkingSet($proc.Handle) | Out-Null
                }
                $trimmedCount++
            }
        } catch {
            # Access denied on some protected system processes is normal
        }
    }
    return $trimmedCount
}

function Stop-TargetProcess {
    param(
        [System.Diagnostics.Process]$Process,
        [string]$Reason
    )
    $memMB = [math]::Round($Process.WorkingSet64 / 1MB, 1)
    if ($DryRun) {
        Write-GuardLog "[DryRun] Would kill '$($Process.ProcessName)' (PID: $($Process.Id), RAM: ${memMB}MB) - Reason: $Reason" "RESCUE"
        return $true
    }
    try {
        Stop-Process -Id $Process.Id -Force -ErrorAction Stop
        Write-GuardLog "Killed '$($Process.ProcessName)' (PID: $($Process.Id), RAM: ${memMB}MB) - Reason: $Reason" "RESCUE"
        return $true
    } catch {
        # Fallback to taskkill /F /T
        try {
            $null = & taskkill.exe /F /T /PID $Process.Id 2>&1
            Write-GuardLog "Force-killed '$($Process.ProcessName)' via taskkill (PID: $($Process.Id), RAM: ${memMB}MB) - Reason: $Reason" "RESCUE"
            return $true
        } catch {
            Write-GuardLog "Failed to kill '$($Process.ProcessName)' (PID: $($Process.Id)): $($_.Exception.Message)" "ERROR"
            return $false
        }
    }
}

function Invoke-BloatwareCleanup {
    $killed = 0
    $bloatList = $script:Config.BloatwareProcesses | ForEach-Object { $_.ToLowerInvariant() }
    $processes = Get-Process -ErrorAction SilentlyContinue
    foreach ($proc in $processes) {
        if (Test-IsProtectedProcess -ProcessName $proc.ProcessName -ProcessId $proc.Id) { continue }
        if ($bloatList -contains $proc.ProcessName.ToLowerInvariant()) {
            if (Stop-TargetProcess -Process $proc -Reason "Bloatware cleanup (SoftLimit reached)") {
                $killed++
            }
        }
    }
    return $killed
}

function Invoke-EmergencyRescue {
    param([double]$CurrentPercent)

    # Group by process name or pick single heaviest non-protected process
    $candidates = Get-Process -ErrorAction SilentlyContinue | Where-Object {
        -not (Test-IsProtectedProcess -ProcessName $_.ProcessName -ProcessId $_.Id)
    } | Sort-Object -Property WorkingSet64 -Descending

    if (-not $candidates -or $candidates.Count -eq 0) {
        Write-GuardLog "Emergency Rescue triggered at ${CurrentPercent}%, but no killable non-protected processes found!" "WARN"
        return
    }

    $heaviest = $candidates | Select-Object -First 1
    $memMB = [math]::Round($heaviest.WorkingSet64 / 1MB, 1)
    $procName = $heaviest.ProcessName

    # If the heaviest is a multi-process browser like chrome/msedge, kill the heaviest instance (or all if needed)
    $reason = "Emergency Rescue: RAM reached ${CurrentPercent}% (Limit: $($script:Config.EmergencyLimitPercent)%)"
    if (Stop-TargetProcess -Process $heaviest -Reason $reason) {
        Send-GuardNotification -Title "SmartRamGuard: دکمه نجات فعال شد!" -Message "مصرف رم به ${CurrentPercent}% رسید. برای نجات سیستم و محافظت از مدل‌های هوش مصنوعی، پروسس سنگین '$procName' (${memMB} MB) بسته شد."
    }
}
#endregion

#region Helper: Google AI Studio (Gemini API)
function Invoke-GeminiProcessAudit {
    $apiKey = $script:Config.GeminiApiKey
    if ([string]::IsNullOrWhiteSpace($apiKey)) {
        Write-GuardLog "GeminiApiKey is empty. Skipping AI process audit." "AI"
        return
    }

    $model = if ($script:Config.GeminiModel) { $script:Config.GeminiModel } else { "gemini-2.5-flash" }
    $uri = "https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=$apiKey"

    $topProcs = Get-Process -ErrorAction SilentlyContinue |
        Where-Object { -not (Test-IsProtectedProcess -ProcessName $_.ProcessName -ProcessId $_.Id) } |
        Sort-Object -Property WorkingSet64 -Descending |
        Select-Object -First 25 |
        ForEach-Object {
            [PSCustomObject]@{
                Name     = $_.ProcessName
                Id       = $_.Id
                MemoryMB = [math]::Round($_.WorkingSet64 / 1MB, 1)
            }
        }

    $procJson = $topProcs | ConvertTo-Json -Compress
    $prompt = @"
You are a Windows system performance expert. Analyze the following list of active non-system, non-AI processes (Name, Id, MemoryMB).
Identify ONLY processes that are clearly unnecessary background bloatware, updaters, or safe-to-close idle apps.
Do NOT include browsers (chrome, msedge, firefox) unless they are clearly background updaters.
Return ONLY a valid JSON array of objects with fields: "Name", "Id", "Reason". If nothing should be closed, return [].
Processes: $procJson
"@

    $body = @{
        contents = @(
            @{
                parts = @(
                    @{ text = $prompt }
                )
            }
        )
        generationConfig = @{
            temperature = 0.1
            responseMimeType = "application/json"
        }
    } | ConvertTo-Json -Depth 6

    try {
        Write-GuardLog "Querying Google AI Studio ($model) for active process audit..." "AI"
        $response = Invoke-RestMethod -Uri $uri -Method Post -ContentType "application/json" -Body $body -TimeoutSec 30
        $rawText = $response.candidates[0].content.parts[0].text
        if ([string]::IsNullOrWhiteSpace($rawText)) {
            Write-GuardLog "Gemini returned empty response." "AI"
            return
        }

        $recommendations = $rawText | ConvertFrom-Json
        if (-not $recommendations -or $recommendations.Count -eq 0) {
            Write-GuardLog "Gemini AI Audit: No unnecessary processes found." "AI"
            return
        }

        foreach ($rec in $recommendations) {
            if (Test-IsProtectedProcess -ProcessName $rec.Name -ProcessId ([int]$rec.Id)) {
                Write-GuardLog "Gemini suggested protected process '$($rec.Name)' - BLOCKED by safety guard." "WARN"
                continue
            }
            Write-GuardLog "Gemini AI Recommendation: Close '$($rec.Name)' (PID: $($rec.Id)) - $($rec.Reason)" "AI"
            if ($script:Config.AiAutoKillEnabled) {
                $target = Get-Process -Id ([int]$rec.Id) -ErrorAction SilentlyContinue
                if ($target -and $target.ProcessName -eq $rec.Name) {
                    if (Stop-TargetProcess -Process $target -Reason "Gemini AI Audit: $($rec.Reason)") {
                        Send-GuardNotification -Title "SmartRamGuard AI" -Message "پروسس غیرضروری '$($rec.Name)' با تشخیص هوش مصنوعی بسته شد: $($rec.Reason)"
                    }
                } elseif ($target) {
                    Write-GuardLog "PID $($rec.Id) name mismatch (expected '$($rec.Name)', found '$($target.ProcessName)') - skipping." "WARN"
                }
            }
        }
    } catch {
        Write-GuardLog "Gemini API error: $($_.Exception.Message)" "ERROR"
    }
}
#endregion

#region Helper: Windows Autorun (Task Scheduler)
function Install-GuardStartup {
    if (-not (Test-IsAdmin)) {
        Write-Host "ERROR: Installing Scheduled Task with Highest privileges requires Administrator rights. Please run PowerShell as Administrator." -ForegroundColor Red
        exit 1
    }
    $taskName = "SmartRamGuard"
    $pwshPath = (Get-Command pwsh.exe -ErrorAction SilentlyContinue).Source
    if (-not $pwshPath) {
        $pwshPath = (Get-Command powershell.exe).Source
    }
    $scriptFullPath = $MyInvocation.ScriptName
    if (-not $scriptFullPath) {
        $scriptFullPath = Join-Path $PSScriptRoot "SmartRamGuard.ps1"
    }

    $action = New-ScheduledTaskAction -Execute $pwshPath -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$scriptFullPath`""
    $trigger = New-ScheduledTaskTrigger -AtLogOn
    $principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Days 3650) -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)

    Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Out-Null
    Write-Host "Scheduled Task '$taskName' registered successfully! It will start automatically at logon with Highest privileges." -ForegroundColor Green
}

function Uninstall-GuardStartup {
    $taskName = "SmartRamGuard"
    if (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
        Write-Host "Scheduled Task '$taskName' removed successfully." -ForegroundColor Yellow
    } else {
        Write-Host "Scheduled Task '$taskName' is not installed." -ForegroundColor Gray
    }
}
#endregion

#region Main Execution
if ($InstallStartup) {
    Install-GuardStartup
    exit 0
}
if ($UninstallStartup) {
    Uninstall-GuardStartup
    exit 0
}

$script:Config = Get-GuardConfig -Path $ConfigPath
$script:ResolvedLogPath = if ([System.IO.Path]::IsPathRooted($script:Config.LogPath)) {
    $script:Config.LogPath
} else {
    Join-Path $PSScriptRoot $script:Config.LogPath
}

Set-HighPriority
$isAdmin = Test-IsAdmin
Write-GuardLog "SmartRamGuard started (Admin: $isAdmin, DryRun: $DryRun, SoftLimit: $($script:Config.SoftLimitPercent)%, EmergencyLimit: $($script:Config.EmergencyLimitPercent)%, AiAutoKill: $($script:Config.AiAutoKillEnabled))" "INFO"

if ($TestAi) {
    Invoke-GeminiProcessAudit
    exit 0
}

$lastAiCheck = Get-Date

while ($true) {
    try {
        # Reload config dynamically so user edits take effect without restart
        $script:Config = Get-GuardConfig -Path $ConfigPath
        $ram = Get-RamStatus

        if ($ram.UsedPercent -ge $script:Config.EmergencyLimitPercent) {
            Write-GuardLog "CRITICAL RAM: $($ram.UsedPercent)% ($($ram.UsedGB)/$($ram.TotalGB) GB). Triggering Emergency Rescue!" "RESCUE"
            Invoke-EmergencyRescue -CurrentPercent $ram.UsedPercent
        } elseif ($ram.UsedPercent -ge $script:Config.SoftLimitPercent) {
            Write-GuardLog "RAM above SoftLimit ($($ram.UsedPercent)% >= $($script:Config.SoftLimitPercent)%). Trimming & cleaning bloatware..." "WARN"
            $trimmed = Invoke-WorkingSetTrim
            $killed = Invoke-BloatwareCleanup
            Write-GuardLog "Cleanup cycle done: Trimmed $trimmed processes, closed $killed bloatware processes." "INFO"
        }

        # Periodic Google AI Studio check
        $hoursSinceAi = ((Get-Date) - $lastAiCheck).TotalHours
        if ($hoursSinceAi -ge $script:Config.AiCheckIntervalHours) {
            Invoke-GeminiProcessAudit
            $lastAiCheck = Get-Date
        }
    } catch {
        Write-GuardLog "Loop error: $($_.Exception.Message)" "ERROR"
    }

    if ($RunOnce) {
        Write-GuardLog "RunOnce completed. Exiting." "INFO"
        break
    }

    Start-Sleep -Seconds $script:Config.CheckIntervalSeconds
}
#endregion
