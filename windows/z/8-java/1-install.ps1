$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot -replace '\\', '/'
$installDir = "$root/slop/install"
$latestDir = "$installDir/latest"
Write-Host "Fetching latest Temurin LTS release info..."
$releases = Invoke-RestMethod -Uri "https://api.adoptium.net/v3/info/available_releases"
$lts = $releases.most_recent_lts
$api = "https://api.adoptium.net/v3/assets/latest/$lts/hotspot"
$query = "architecture=x64&image_type=jdk&os=windows"
$assets = Invoke-RestMethod -Uri "$api`?$query"
$pkg = ($assets | Select-Object -First 1).binary.package
if (-not $pkg) {
  throw "No Temurin JDK LTS asset found for Windows x64."
}
New-Item -ItemType Directory -Force -Path $installDir | Out-Null
$archivePath = "$installDir/$($pkg.name)"
if (Test-Path $archivePath) {
  Write-Host "Archive already exists, skipping download: $($pkg.name)"
} else {
  Write-Host "Downloading $($pkg.name)..."
  Invoke-WebRequest -Uri $pkg.link -OutFile $archivePath
}
Write-Host "Extracting and flattening into $latestDir..."
if (Test-Path $latestDir) {
  Remove-Item -Recurse -Force $latestDir
}
$tmpDir = "$installDir/_tmp_extract"
if (Test-Path $tmpDir) {
  Remove-Item -Recurse -Force $tmpDir
}
New-Item -ItemType Directory -Force -Path $tmpDir | Out-Null
Expand-Archive -Path $archivePath -DestinationPath $tmpDir -Force
$inner = Get-ChildItem -Path $tmpDir -Directory | Select-Object -First 1
if ($inner) {
  Move-Item -Path $inner.FullName -Destination $latestDir
  Remove-Item -Recurse -Force $tmpDir
} else {
  Move-Item -Path $tmpDir -Destination $latestDir
}
Write-Host "Done. Temurin JDK $lts installed at $latestDir"
