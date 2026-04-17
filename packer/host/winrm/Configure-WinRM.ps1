[CmdletBinding()]
param(
    [ValidateSet('HTTP', 'HTTPS')]
    [string]$Transport = 'HTTPS',

    [int]$HttpPort = 5985,

    [int]$HttpsPort = 5986,

    [string]$CertificateThumbprint,

    [int]$MaxTimeoutMs = 1800000,

    [int]$MaxMemoryPerShellMB = 1024,

    [switch]$AllowUnencrypted,

    [switch]$EnableBasicAuth
)

$ErrorActionPreference = 'Stop'

Write-Host 'Enabling PowerShell remoting and WinRM service...'
Enable-PSRemoting -SkipNetworkProfileCheck -Force
Set-Service -Name WinRM -StartupType Automatic
Start-Service -Name WinRM

Write-Host 'Applying WinRM service limits...'
Set-WSManInstance -ResourceURI winrm/config -ValueSet @{ MaxTimeoutms = "$MaxTimeoutMs" }
Set-WSManInstance -ResourceURI winrm/config/winrs -ValueSet @{ MaxMemoryPerShellMB = "$MaxMemoryPerShellMB" }

Write-Host 'Configuring WinRM authentication...'
Set-WSManInstance -ResourceURI winrm/config/service/auth -ValueSet @{
    Basic     = $EnableBasicAuth.IsPresent
    Negotiate = $true
    Kerberos  = $true
}

Set-WSManInstance -ResourceURI winrm/config/service -ValueSet @{
    AllowUnencrypted = $AllowUnencrypted.IsPresent
}

Write-Host 'Removing existing listeners...'
Get-ChildItem -Path WSMan:\localhost\Listener -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

if ($Transport -eq 'HTTP') {
    Write-Host "Creating HTTP listener on port $HttpPort..."
    New-WSManInstance -ResourceURI winrm/config/Listener -SelectorSet @{
        Transport = 'HTTP'
        Address   = '*'
    } -ValueSet @{
        Port = "$HttpPort"
    } | Out-Null

    if (-not (Get-NetFirewallRule -DisplayName "WinRM HTTP $HttpPort" -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -DisplayName "WinRM HTTP $HttpPort" -Direction Inbound -Action Allow -Protocol TCP -LocalPort $HttpPort | Out-Null
    }
}
else {
    if ([string]::IsNullOrWhiteSpace($CertificateThumbprint)) {
        throw 'CertificateThumbprint is required when Transport is HTTPS.'
    }

    Write-Host "Creating HTTPS listener on port $HttpsPort..."
    New-WSManInstance -ResourceURI winrm/config/Listener -SelectorSet @{
        Transport = 'HTTPS'
        Address   = '*'
    } -ValueSet @{
        CertificateThumbprint = $CertificateThumbprint
        Port                  = "$HttpsPort"
    } | Out-Null

    if (-not (Get-NetFirewallRule -DisplayName "WinRM HTTPS $HttpsPort" -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -DisplayName "WinRM HTTPS $HttpsPort" -Direction Inbound -Action Allow -Protocol TCP -LocalPort $HttpsPort | Out-Null
    }
}

Write-Host 'WinRM configuration complete.'
Write-Host "Transport: $Transport"
if ($Transport -eq 'HTTP') {
    Write-Host "Listener: http://<hyperv-host>:$HttpPort/wsman"
}
else {
    Write-Host "Listener: https://<hyperv-host>:$HttpsPort/wsman"
}
