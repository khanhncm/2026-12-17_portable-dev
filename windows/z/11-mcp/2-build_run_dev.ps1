$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
  Write-Host "Building rust ..."
  cargo run
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
  Pop-Location
}
