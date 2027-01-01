param(
  [string]$Repo = 'vgmstream/vgmstream-releases',
  [string]$AssetName = 'vgmstream-win64.zip'
)
$ErrorActionPreference = 'Stop'
$SlopDir = "$PSScriptRoot/slop/install/latest"
$BinDir = "$SlopDir/bin"
if (-not (Test-Path $SlopDir)) {
  New-Item -ItemType Directory -Path $SlopDir -Force | Out-Null
}
Write-Host "Fetching latest $Repo release..."
$Rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest"
$Asset = $Rel.assets | Where-Object { $_.name -eq $AssetName } | Select-Object -First 1
if (-not $Asset) {
  throw "Asset $AssetName not found in $Repo"
}
$ZipPath = "$SlopDir/$AssetName"
Write-Host "Downloading $AssetName ($($Asset.updated_at))..."
Invoke-WebRequest -Uri $Asset.browser_download_url -OutFile $ZipPath
if (Test-Path $BinDir) {
  Write-Host "Clearing previous $BinDir..."
  Remove-Item -Path "$BinDir/*" -Recurse -Force
} else {
  New-Item -ItemType Directory -Path $BinDir -Force | Out-Null
}
Write-Host "Extracting $AssetName to $BinDir..."
7z x $ZipPath "-o$BinDir" -y | Out-Null
if ($LASTEXITCODE -ne 0) {
  throw "7z failed with exit code $LASTEXITCODE"
}
if (-not (Test-Path "$BinDir/vgmstream-cli.exe")) {
  throw "vgmstream-cli.exe not found in $BinDir"
}
Write-Host "vgmstream $($Rel.tag_name) ($($Asset.updated_at)) installed to $BinDir/vgmstream-cli.exe"
