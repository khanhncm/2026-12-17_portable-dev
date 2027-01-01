param(
  [string]$Url = 'https://code.visualstudio.com/sha/download?build=insider&os=win32-x64-archive',
  [string]$OutDir = "$PSScriptRoot/slop/install/latest"
)
$extensions = @(
  'be5invis.vscode-custom-css',
  'google.google-antigravity'
)
$ErrorActionPreference = 'Stop'
$slop = "$PSScriptRoot/slop"
$zip = "$slop/vscode-insider-win32-x64.zip"
$dataDir = "$OutDir/data"
Write-Host "Ensuring directories..."
New-Item -ItemType Directory -Path $slop, $OutDir, $dataDir -Force | Out-Null
if (-not (Test-Path $zip)) {
  Write-Host "Downloading VS Code Insiders archive..."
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
$exe = "$OutDir/Code - Insiders.exe"
if (-not (Test-Path $exe)) {
  throw "Missing $exe"
}
Write-Host "VS Code Insiders portable installed to $exe"
