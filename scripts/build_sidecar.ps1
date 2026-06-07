param(
  [string]$Python = "python",
  [string]$UpstreamRef = "70de3cc5611e69aae7d5756efffb8852c63b7e64",
  [int]$Port = 8776
)

$ErrorActionPreference = "Stop"

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$BuildRoot = Join-Path $RepoRoot "build"
$SearxngRoot = Join-Path $BuildRoot "source/searxng"
$PackageRoot = Join-Path $RepoRoot "dist/looker"
$VenvRoot = Join-Path $PackageRoot "venv"
$ConfigRoot = Join-Path $PackageRoot "config"

function Invoke-Native {
  param(
    [Parameter(Mandatory = $true)]
    [string]$FilePath,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Arguments
  )

  & $FilePath @Arguments
  if ($LASTEXITCODE -ne 0) {
    throw "$FilePath failed with exit code $LASTEXITCODE"
  }
}

& (Join-Path $PSScriptRoot "prepare_source.ps1") -UpstreamRef $UpstreamRef -BuildRoot "build"

if (Test-Path $PackageRoot) {
  Remove-Item -LiteralPath $PackageRoot -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $PackageRoot, $ConfigRoot | Out-Null

Invoke-Native $Python -m venv $VenvRoot
$VenvPython = Join-Path $VenvRoot "Scripts/python.exe"

Invoke-Native $VenvPython -m pip install -U pip setuptools wheel pyyaml msgspec typing-extensions pybind11
Invoke-Native $VenvPython -m pip install --use-pep517 --no-build-isolation $SearxngRoot

Copy-Item -LiteralPath (Join-Path $RepoRoot "config/vincea-settings.yml") -Destination (Join-Path $ConfigRoot "settings.yml") -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot "LICENSE") -Destination (Join-Path $PackageRoot "LICENSE") -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot "NOTICE.md") -Destination (Join-Path $PackageRoot "NOTICE.md") -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot "SOURCE_MANIFEST.md") -Destination (Join-Path $PackageRoot "SOURCE_MANIFEST.md") -Force

$settingsPath = Join-Path $ConfigRoot "settings.yml"
(Get-Content -LiteralPath $settingsPath) `
  -replace 'secret_key: "replace-at-package-build-time"', ('secret_key: "vincea-looker-local-sidecar-' + [guid]::NewGuid().ToString("N") + '"') `
  -replace 'port: 8776', ("port: " + $Port) |
  Set-Content -LiteralPath $settingsPath -Encoding UTF8

$startCmd = @"
@echo off
set "LOOKER_HOME=%~dp0"
set "SEARXNG_SETTINGS_PATH=%LOOKER_HOME%config\settings.yml"
set "SEARXNG_BIND_ADDRESS=127.0.0.1"
if "%VINCEA_LOOKER_PORT%"=="" set "VINCEA_LOOKER_PORT=$Port"
set "SEARXNG_PORT=%VINCEA_LOOKER_PORT%"
"%LOOKER_HOME%venv\Scripts\python.exe" -m searx.webapp
"@

Set-Content -LiteralPath (Join-Path $PackageRoot "start-looker.cmd") -Value $startCmd -Encoding ASCII

Write-Host "Built Looker sidecar package: $PackageRoot"
Write-Host "Copy this folder to Vincea installer resources as resources/looker."
