$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$icoPath = Join-Path $root "assets\logo.ico"
$exePath = Join-Path $root "SmartRamGuard.exe"
$csPath = Join-Path $env:TEMP "SmartRamGuardLauncher.cs"

$csCode = @'
using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;

static class Program {
    [STAThread]
    static void Main() {
        string dir = AppDomain.CurrentDomain.BaseDirectory;
        string script = Path.Combine(dir, "Launch-SmartRamGuard-UI.ps1");
        if (!File.Exists(script)) {
            MessageBox.Show("Launch-SmartRamGuard-UI.ps1 not found.", "SmartRamGuard", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return;
        }
        string shell = "pwsh.exe";
        try {
            var p = new Process();
            p.StartInfo.FileName = shell;
            p.StartInfo.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File \"" + script + "\"";
            p.StartInfo.WorkingDirectory = dir;
            p.StartInfo.UseShellExecute = false;
            p.StartInfo.CreateNoWindow = true;
            p.Start();
        } catch {
            var p = new Process();
            p.StartInfo.FileName = "powershell.exe";
            p.StartInfo.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File \"" + script + "\"";
            p.StartInfo.WorkingDirectory = dir;
            p.StartInfo.UseShellExecute = false;
            p.StartInfo.CreateNoWindow = true;
            p.Start();
        }
    }
}
'@

Set-Content -Path $csPath -Value $csCode -Encoding UTF8

$csc = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /target:winexe /optimize+ /win32icon:"$icoPath" /out:"$exePath" /r:System.Windows.Forms.dll "$csPath"
if ($LASTEXITCODE -ne 0) { throw "csc.exe failed with exit code $LASTEXITCODE" }

# Self-sign for local Windows trust
$certSubject = "CN=SmartRamGuard Local"
$cert = Get-ChildItem Cert:\CurrentUser\My | Where-Object { $_.Subject -eq $certSubject } | Select-Object -First 1
if (-not $cert) {
    $cert = New-SelfSignedCertificate -Type CodeSigningCert -Subject $certSubject -CertStoreLocation Cert:\CurrentUser\My
}

$rootStore = New-Object System.Security.Cryptography.X509Certificates.X509Store("Root", "CurrentUser")
$rootStore.Open("ReadWrite")
if (-not ($rootStore.Certificates | Where-Object { $_.Thumbprint -eq $cert.Thumbprint })) {
    $rootStore.Add($cert)
}
$rootStore.Close()

$pubStore = New-Object System.Security.Cryptography.X509Certificates.X509Store("TrustedPublisher", "CurrentUser")
$pubStore.Open("ReadWrite")
if (-not ($pubStore.Certificates | Where-Object { $_.Thumbprint -eq $cert.Thumbprint })) {
    $pubStore.Add($cert)
}
$pubStore.Close()

$sig = Set-AuthenticodeSignature -FilePath $exePath -Certificate $cert
Write-Host "Built: $exePath"
Write-Host "Signature Status: $($sig.Status)"
