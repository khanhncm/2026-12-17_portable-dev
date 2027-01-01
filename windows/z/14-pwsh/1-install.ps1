param(
  [string]$Repo = 'PowerShell/PowerShell',
  [string]$Target = 'win-x64'
)
$ErrorActionPreference = 'Stop'
$SlopDir = "$PSScriptRoot/slop/install/latest"
$BinDir = "$SlopDir/bin"
if (-not (Test-Path $SlopDir)) {
  New-Item -ItemType Directory -Path $SlopDir -Force | Out-Null
}
Write-Host "Fetching latest $Repo release..."
$Rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest"
$Asset = $Rel.assets | Where-Object { $_.name -like "*-$Target.zip" } | Select-Object -First 1
if (-not $Asset) {
  throw "No asset found for $Target"
}
$ZipPath = "$SlopDir/$($Asset.name)"
$NeedDownload = -not (Test-Path $ZipPath)
if ($NeedDownload) {
  Write-Host "Downloading $($Asset.name)..."
  Invoke-WebRequest -Uri $Asset.browser_download_url -OutFile $ZipPath
} else {
  Write-Host "Skipping download: $($Asset.name) already exists."
}
if (Test-Path $BinDir) {
  Write-Host "Clearing previous $BinDir..."
  Remove-Item -Path "$BinDir/*" -Recurse -Force
} else {
  New-Item -ItemType Directory -Path $BinDir -Force | Out-Null
}
Write-Host "Extracting $($Asset.name) to $BinDir..."
7z x $ZipPath "-o$BinDir" -y | Out-Null
if ($LASTEXITCODE -ne 0) {
  throw "7z failed with exit code $LASTEXITCODE"
}
Write-Host "pwsh $($Rel.tag_name) installed to $BinDir/pwsh.exe"
