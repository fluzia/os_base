[CmdletBinding()]
param(
    [string]$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')).Path,

    [string]$TemplateDirectory = 'os_base\rocky\hyper_v\rocky9',

    [string]$VarsFile = 'rocky9-base.auto.pkrvars.hcl',

    [switch]$RunInit,

    [switch]$RunFmt,

    [switch]$RunValidate
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command packer -ErrorAction SilentlyContinue)) {
    throw 'packer is not installed or not present in PATH.'
}

$templatePath = Join-Path $ProjectRoot $TemplateDirectory
if (-not (Test-Path $templatePath)) {
    throw "Template directory not found: $templatePath"
}

Push-Location $templatePath
try {
    if ($RunInit) {
        & packer init .
        if ($LASTEXITCODE -ne 0) {
            throw 'packer init failed.'
        }
    }

    if ($RunFmt) {
        & packer fmt .
        if ($LASTEXITCODE -ne 0) {
            throw 'packer fmt failed.'
        }
    }

    if ($RunValidate) {
        & packer validate -var-file=$VarsFile .
        if ($LASTEXITCODE -ne 0) {
            throw 'packer validate failed.'
        }
    }

    & packer build -var-file=$VarsFile .
    if ($LASTEXITCODE -ne 0) {
        throw 'packer build failed.'
    }
}
finally {
    Pop-Location
}
