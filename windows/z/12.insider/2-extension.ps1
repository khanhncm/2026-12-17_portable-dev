param(
  [string[]]$extensions = @(
    'be5invis.vscode-custom-css',
    'google.google-antigravity'
  )
)
$ErrorActionPreference = 'Stop'
$appRoot = "$PSScriptRoot/slop/install/latest"
$exe = "$appRoot/bin/code-insiders.cmd"
if (-not (Test-Path $exe)) {
  throw "Missing $exe"
}
Write-Host "Listing installed extensions..."
$env:VSCODE_PORTABLE = "$appRoot/data"
& $exe --list-extensions
if ($LASTEXITCODE -ne 0) {
  throw "Failed to list extensions (exit code $LASTEXITCODE)"
}
foreach ($ext in $extensions) {
  Write-Host "Installing $ext..."
  & $exe --install-extension $ext
  if ($LASTEXITCODE -ne 0) {
    throw "Failed to install $ext (exit code $LASTEXITCODE)"
  }
}
