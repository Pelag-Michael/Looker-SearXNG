param(
  [int]$Port = 8776
)

$ErrorActionPreference = "Stop"

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$PackageRoot = Join-Path $RepoRoot "dist/looker"
$StartCmd = Join-Path $PackageRoot "start-looker.cmd"

function Stop-ProcessTree {
  param([int]$RootProcessId)

  $children = Get-CimInstance Win32_Process | Where-Object { $_.ParentProcessId -eq $RootProcessId }
  foreach ($child in $children) {
    Stop-ProcessTree -RootProcessId ([int]$child.ProcessId)
  }

  Stop-Process -Id $RootProcessId -Force -ErrorAction SilentlyContinue
}

if (!(Test-Path $StartCmd)) {
  throw "Sidecar package not found. Run scripts/build_sidecar.ps1 first."
}

$env:VINCEA_LOOKER_PORT = [string]$Port
$process = Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "`"$StartCmd`"" -PassThru -WindowStyle Hidden

try {
  $deadline = (Get-Date).AddSeconds(30)
  do {
    try {
      $health = Invoke-WebRequest -UseBasicParsing -Uri "http://127.0.0.1:$Port/healthz" -TimeoutSec 2
      if ($health.StatusCode -eq 200) {
        break
      }
    } catch {
      Start-Sleep -Milliseconds 350
    }
  } while ((Get-Date) -lt $deadline)

  $response = Invoke-WebRequest -UseBasicParsing -Uri "http://127.0.0.1:$Port/search?q=React%2019&format=json" -TimeoutSec 15
  $json = $response.Content | ConvertFrom-Json
  Write-Host ("Result count: " + $json.results.Count)
  if ($json.results.Count -le 0) {
    throw "Search returned no results."
  }
} finally {
  if (!$process.HasExited) {
    Stop-ProcessTree -RootProcessId $process.Id
  }
}
