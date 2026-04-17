[CmdletBinding()]
param(
    [string]$HyperVHost = '10.10.4.84',

    [string]$Username = 'Administrator',

    [string]$Password = '',

    [string]$ProjectRoot = 'C:\Build\os_base',

    [switch]$RunInit,

    [switch]$RunFmt,

    [switch]$RunValidate
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($Password)) {
    throw 'Set the Password parameter before invoking the remote build.'
}

$securePassword = ConvertTo-SecureString $Password -AsPlainText -Force
$credential = New-Object System.Management.Automation.PSCredential($Username, $securePassword)

$session = New-PSSession -ComputerName $HyperVHost -Authentication Basic -Credential $credential
try {
    Invoke-Command -Session $session -ScriptBlock {
        param(
            [string]$RemoteProjectRoot,
            [bool]$RemoteRunInit,
            [bool]$RemoteRunFmt,
            [bool]$RemoteRunValidate
        )

        & (Join-Path $RemoteProjectRoot 'os_base\rocky\hyper_v\host\Invoke-PackerBuild.ps1') `
            -ProjectRoot $RemoteProjectRoot `
            -RunInit:$RemoteRunInit `
            -RunFmt:$RemoteRunFmt `
            -RunValidate:$RemoteRunValidate
    } -ArgumentList $ProjectRoot, $RunInit.IsPresent, $RunFmt.IsPresent, $RunValidate.IsPresent
}
finally {
    if ($session) {
        Remove-PSSession $session
    }
}
