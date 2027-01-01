$ErrorActionPreference = 'Stop'
$SlopDir = "$PSScriptRoot/slop"
$BinDir = "$SlopDir/install/latest/bin"
$DataDir = "$SlopDir/data"
$OutPath = "$BinDir/agy.exe"
Write-Host "Ensuring directories..."
New-Item -ItemType Directory -Path $BinDir, $DataDir -Force | Out-Null
Write-Host "Fetching official install.ps1..."
$InstallScript = Invoke-RestMethod -Uri 'https://antigravity.google/cli/install.ps1'
if ($InstallScript -notmatch '\$DOWNLOAD_BASE_URL\s*=\s*"([^"]+)"') {
  throw 'Failed to parse DOWNLOAD_BASE_URL from install.ps1'
}
$BaseUrl = $Matches[1]
Write-Host "Fetching windows_amd64 manifest..."
$Manifest = Invoke-RestMethod -Uri "$BaseUrl/manifests/windows_amd64.json"
if (Test-Path $OutPath) {
  $ExistingHash = (Get-FileHash $OutPath -Algorithm SHA512).Hash.ToLower()
  if ($ExistingHash -eq $Manifest.sha512.ToLower()) {
    Write-Host "agy $($Manifest.version) already up to date at $OutPath"
    return
  }
}
Write-Host "Downloading agy $($Manifest.version)..."
$ProgressPreference = 'SilentlyContinue'
Invoke-WebRequest -Uri $Manifest.url -OutFile $OutPath
Write-Host "Verifying SHA512..."
$ActualHash = (Get-FileHash $OutPath -Algorithm SHA512).Hash.ToLower()
if ($ActualHash -ne $Manifest.sha512.ToLower()) {
  Remove-Item $OutPath -Force -ErrorAction SilentlyContinue
  throw 'SHA512 checksum mismatch'
}
Unblock-File -Path $OutPath -ErrorAction SilentlyContinue
Write-Host "agy $($Manifest.version) installed to $OutPath"
