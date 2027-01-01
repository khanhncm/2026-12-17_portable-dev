param(
  [string]$Url = 'https://astral.sh/uv/install.ps1'
)
$ErrorActionPreference = 'Stop'
$installDir = "$PSScriptRoot/slop/install/latest"
if (-not (Test-Path $installDir)) {
  New-Item -ItemType Directory -Path $installDir -Force | Out-Null
}
$installDir = (Resolve-Path $installDir).Path -replace '\\', '/'
$installer = "$installDir/uv-install.ps1"
if (-not (Test-Path $installer)) {
  Write-Host "Downloading $Url -> $installer"
  Invoke-WebRequest -Uri $Url -OutFile $installer
}
$env:UV_INSTALL_DIR = $installDir
$env:UV_NO_MODIFY_PATH = '1'
Write-Host "Installing uv -> $installDir"
& $installer
