param(
  [string]$Url = 'https://dot.net/v1/dotnet-install.ps1',
  [string]$Channel = 'STS'
)
$ErrorActionPreference = 'Stop'
$installDir = "$PSScriptRoot/slop/install/latest"
if (-not (Test-Path $installDir)) {
  New-Item -ItemType Directory -Path $installDir -Force | Out-Null
}
$installDir = (Resolve-Path $installDir).Path -replace '\\', '/'
$installer = "$installDir/dotnet-install.ps1"
if (-not (Test-Path $installer)) {
  Write-Host "Downloading $Url -> $installer"
  Invoke-WebRequest -Uri $Url -OutFile $installer
}
Write-Host "Installing .NET ($Channel) -> $installDir"
& $installer -Channel $Channel -InstallDir $installDir -NoPath
