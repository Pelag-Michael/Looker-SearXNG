param(
  [string]$UpstreamRepo = "https://github.com/searxng/searxng.git",
  [string]$UpstreamRef = "70de3cc5611e69aae7d5756efffb8852c63b7e64",
  [string]$BuildRoot = "build"
)

$ErrorActionPreference = "Stop"

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$BuildRootPath = Join-Path $RepoRoot $BuildRoot
$SourceRoot = Join-Path $BuildRootPath "source"
$SearxngRoot = Join-Path $SourceRoot "searxng"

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

if (Test-Path $SourceRoot) {
  # Reset ACLs recursively before deletion — prevents "Permission denied" on .pack files
  # left by failed git clone/fetch operations (Windows Defender holding temp pack file).
  try { icacls $SourceRoot /grant "${env:USERNAME}:(OI)(CI)F" /T /Q 2>$null } catch {}
  cmd /c "rmdir /s /q `"$SourceRoot`""
}

New-Item -ItemType Directory -Force -Path $SourceRoot | Out-Null

$CheckoutPaths = @(
  "searx",
  "searxng_extra",
  "client",
  "setup.py",
  "requirements.txt",
  "requirements-server.txt",
  "requirements-dev.txt",
  "babel.cfg",
  "manage",
  "utils/templates/etc/searxng/settings.yml",
  "README.rst",
  "LICENSE",
  "AUTHORS.rst",
  "CHANGELOG.rst"
)

Invoke-Native git clone --no-checkout $UpstreamRepo $SearxngRoot
Invoke-Native git -C $SearxngRoot fetch --depth 1 origin $UpstreamRef
Invoke-Native git -C $SearxngRoot checkout FETCH_HEAD -- @CheckoutPaths
Invoke-Native git -C $SearxngRoot apply (Join-Path $RepoRoot "patches/0001-windows-guard-valkeydb-pwd.patch")

Write-Host "Prepared patched source: $SearxngRoot"
