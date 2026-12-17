$ErrorActionPreference = "Stop"
$root = $PSScriptRoot -replace '\\', '/'
$installDir = "$root/slop/install"
$latestDir = "$installDir/latest"
$apiUrl = "https://api.github.com/repos/NationalSecurityAgency/ghidra/releases/latest"
Write-Host "Fetching latest Ghidra release info..."
$release = Invoke-RestMethod -Uri $apiUrl -Headers @{ "User-Agent" = "pwsh" }
$asset = $release.assets | Where-Object { $_.name -like "*.zip" } | Select-Object -First 1
if (-not $asset) {
  throw "No zip asset found in latest release."
}
$archivePath = "$installDir/$($asset.name)"
if (-not (Test-Path $installDir)) {
  New-Item -ItemType Directory -Path $installDir -Force | Out-Null
}
if (Test-Path $archivePath) {
  Write-Host "Archive already exists, skipping download: $($asset.name)"
} else {
  Write-Host "Downloading $($asset.name)..."
  Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $archivePath
}
if (Test-Path $latestDir) {
  Write-Host "Cleaning existing latest directory..."
  Remove-Item -Path $latestDir -Recurse -Force
}
Write-Host "Extracting $($asset.name) flat to $latestDir..."
$tempDir = "$installDir/_tmp_extract"
if (Test-Path $tempDir) {
  Remove-Item -Path $tempDir -Recurse -Force
}
& 7z x $archivePath "-o$tempDir" -y | Out-Null
if ($LASTEXITCODE -ne 0) {
  throw "7z extraction failed with exit code $LASTEXITCODE"
}
$inner = Get-ChildItem -Path $tempDir -Directory | Select-Object -First 1
if (-not $inner) {
  throw "Expected top-level folder inside archive."
}
Move-Item -Path $inner.FullName -Destination $latestDir
Remove-Item -Path $tempDir -Recurse -Force
Write-Host "Done! Ghidra installed at $latestDir"
