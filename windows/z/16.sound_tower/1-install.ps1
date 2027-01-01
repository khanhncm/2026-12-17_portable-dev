param(
  [string]$Repo = 'khanhncm/2026-12-28_audio_player',
  [string]$Tag = 'latest',
  [string]$AssetName = 'sound_tower-windows-x86_64.zip'
)
$ErrorActionPreference = 'Stop'
$SlopDir = "$PSScriptRoot/slop/install/latest"
$BinDir = "$SlopDir/bin"
if (-not (Test-Path $SlopDir)) {
  New-Item -ItemType Directory -Path $SlopDir -Force | Out-Null
}
Write-Host "Fetching $Tag release for $Repo..."
$Rel = gh release view $Tag -R $Repo --json tagName,assets | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) {
  throw "gh release view failed for $Repo ($Tag)"
}
$Asset = $Rel.assets | Where-Object { $_.name -eq $AssetName } | Select-Object -First 1
if (-not $Asset) {
  throw "Asset $AssetName not found in $Repo ($Tag)"
}
Write-Host "Downloading $AssetName ($($Asset.updatedAt))..."
gh release download $Tag -R $Repo --pattern $AssetName --dir $SlopDir --clobber
if ($LASTEXITCODE -ne 0) {
  throw "gh release download failed with exit code $LASTEXITCODE"
}
$ZipPath = "$SlopDir/$AssetName"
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
$Exe = Get-ChildItem -Path $BinDir -Filter '*.exe' -Recurse | Select-Object -First 1
if (-not $Exe) {
  throw "No .exe found in $BinDir"
}
Write-Host "sound_tower $($Rel.tagName) ($($Asset.updatedAt)) installed to $($Exe.FullName)"
