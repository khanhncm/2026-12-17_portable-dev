param(
  [string]$Repo = "BurntSushi/ripgrep",
  [string]$Target = "x86_64-pc-windows-msvc"
)
$ErrorActionPreference = "Stop"
$SlopDir = "$PSScriptRoot/slop/install/latest"
$BinDir = "$SlopDir/bin"
if (-not (Test-Path $BinDir)) {
  New-Item -ItemType Directory -Path $BinDir -Force | Out-Null
}
Write-Host "Fetching latest $Repo release..."
$Rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest"
$Asset = $Rel.assets | Where-Object { $_.name -like "*$Target.zip" } | Select-Object -First 1
if (-not $Asset) {
  throw "No asset found for $Target"
}
$ZipPath = "$SlopDir/$($Asset.name)"
if (-not (Test-Path $ZipPath)) {
  Write-Host "Downloading $($Asset.name)..."
  Invoke-WebRequest -Uri $Asset.browser_download_url -OutFile $ZipPath
} else {
  Write-Host "Skipping download: $($Asset.name) already exists."
}
Write-Host "Extracting rg.exe to $BinDir..."
7z e $ZipPath rg.exe "-o$BinDir" -r -y | Out-Null
if ($LASTEXITCODE -ne 0) {
  throw "7z failed with exit code $LASTEXITCODE"
}
Write-Host "ripgrep $($Rel.tag_name) installed to $BinDir/rg.exe"
