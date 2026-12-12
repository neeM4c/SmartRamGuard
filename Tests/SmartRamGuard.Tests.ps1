$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$configPath = Join-Path $root "config.json"

Write-Host "Running SmartRamGuard Tests..." -ForegroundColor Cyan

# 1. Config validation
$cfg = Get-Content $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($cfg.SoftLimitPercent -ne 90) { throw "Expected SoftLimitPercent=90" }
if ($cfg.EmergencyLimitPercent -ne 97) { throw "Expected EmergencyLimitPercent=97" }
if ($null -eq $cfg.AiAutoKillEnabled) { throw "Missing AiAutoKillEnabled" }
if (-not $cfg.ProtectedProcesses -or $cfg.ProtectedProcesses.Count -lt 5) { throw "ProtectedProcesses missing" }
Write-Host "[PASS] config.json schema & defaults" -ForegroundColor Green

# 2. Dot-source helper functions by running -RunOnce -DryRun
$output = & pwsh -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "SmartRamGuard.ps1") -RunOnce -DryRun 2>&1
if ($LASTEXITCODE -ne 0) {
    throw "SmartRamGuard.ps1 -RunOnce -DryRun failed with exit code $LASTEXITCODE"
}
if (-not ($output -match "SmartRamGuard started")) {
    throw "Expected startup log message not found"
}
Write-Host "[PASS] SmartRamGuard.ps1 -RunOnce -DryRun execution" -ForegroundColor Green

# 3. Verify log file was created
$logFile = Join-Path $root $cfg.LogPath
if (-not (Test-Path $logFile)) {
    throw "Log file was not created at $logFile"
}
Write-Host "[PASS] Log file created at $logFile" -ForegroundColor Green

Write-Host "All tests passed!" -ForegroundColor Green
