$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
  Write-Host "step: cargo run"
  cargo run
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
  Pop-Location
}
