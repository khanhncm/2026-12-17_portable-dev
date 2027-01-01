param(
  [string]$Url = 'https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl-shared.zip',
  [string]$OutDir = "$PSScriptRoot/slop/install/latest"
)
$ErrorActionPreference = 'Stop'
$dest = [System.IO.Path]::GetFullPath($OutDir)
$zip = "$dest/ffmpeg-master-latest-win64-gpl-shared.zip"
$tmp = "$dest/_tmp"
if (-not (Test-Path $dest)) {
  New-Item -ItemType Directory -Path $dest -Force | Out-Null
}
if (-not (Test-Path $zip)) {
  Write-Host "downloading $Url"
  Invoke-WebRequest -Uri $Url -OutFile $zip
} else {
  Write-Host "reusing $zip"
}
if (Test-Path $tmp) {
  Remove-Item $tmp -Recurse -Force
}
Write-Host "extracting $zip"
7z x $zip "-o$tmp" -y | Out-Null
if ($LASTEXITCODE -ne 0) {
  throw "7z failed with exit code $LASTEXITCODE"
}
$inner = Get-ChildItem $tmp -Directory | Select-Object -First 1
if (-not $inner) {
  throw "extracted folder not found in $tmp"
}
Get-ChildItem $inner.FullName | Move-Item -Destination $dest -Force
Remove-Item $tmp -Recurse -Force
$exe = "$dest/bin/ffmpeg.exe"
if (-not (Test-Path $exe)) {
  throw "missing $exe"
}
Write-Host "installed $exe"
