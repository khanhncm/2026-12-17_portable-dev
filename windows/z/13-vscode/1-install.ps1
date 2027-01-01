param(
  [string]$Url = 'https://code.visualstudio.com/sha/download?build=stable&os=win32-x64-archive',
  [string]$OutDir = "$PSScriptRoot/slop/install/latest"
)
$ErrorActionPreference = 'Stop'
$slop = "$PSScriptRoot/slop"
$zip = "$slop/vscode-win32-x64.zip"
$dataDir = "$OutDir/data"
Write-Host "Ensuring directories..."
New-Item -ItemType Directory -Path $slop, $OutDir, $dataDir -Force | Out-Null
if (-not (Test-Path $zip)) {
  Write-Host "Downloading VS Code archive..."
  $tmpZip = "$zip.tmp"
  Invoke-WebRequest -Uri $Url -OutFile $tmpZip
  Move-Item -Path $tmpZip -Destination $zip -Force
} else {
  Write-Host "Skipping download: $zip already exists."
}
Write-Host "Extracting $zip to $OutDir..."
7z x $zip "-o$OutDir" -y | Out-Null
if ($LASTEXITCODE -ne 0) {
  throw "7z failed with exit code $LASTEXITCODE"
}
$exe = "$OutDir/Code.exe"
if (-not (Test-Path $exe)) {
  throw "Missing $exe"
}
Write-Host "VS Code portable installed to $exe"