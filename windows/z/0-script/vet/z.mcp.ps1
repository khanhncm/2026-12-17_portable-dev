$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../../..").Path -replace '\\', '/'
$script = "$root/z/11.mcp/2.build.run.dev.ps1"
if (-not (Test-Path $script)) {
  throw "Missing script: $script"
}
Write-Host "Running $script ..."
& $script
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }