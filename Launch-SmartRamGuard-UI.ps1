$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$port = 8765
$url = "http://127.0.0.1:$port"

Write-Host "Starting SmartRamGuard UI server at $url ..." -ForegroundColor Cyan
$serverProc = Start-Process -FilePath "python" -ArgumentList "`"$root\ui\server.py`"" -PassThru -WindowStyle Hidden

Start-Sleep -Milliseconds 900

$edgePath = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
if (Test-Path $edgePath) {
    Start-Process -FilePath $edgePath -ArgumentList "--app=$url", "--window-size=1220,820"
} else {
    Start-Process $url
}

Write-Host "SmartRamGuard UI launched (Server PID: $($serverProc.Id))." -ForegroundColor Green
