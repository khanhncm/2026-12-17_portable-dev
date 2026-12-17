param(
  [string]$InstallDir = '~/z/6.ffmpeg/slop/install/latest/bin',
  [switch]$PersistUserEnv = $true
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path "$InstallDir/ffmpeg.exe")) {
  throw "ffmpeg.exe not found in $InstallDir"
}
$root = (Resolve-Path $InstallDir).Path -replace '\\', '/'
$currentPaths = $env:PATH -split ';' | Where-Object { $_ -and ($_ -ne $root) }
$env:PATH = (@($root) + $currentPaths) -join ';'
if ($PersistUserEnv) {
  $userPath = [Environment]::GetEnvironmentVariable('PATH', 'User')
  $cleanUserPaths = @($userPath -split ';' | Where-Object { $_ -and ($_ -ne $root) })
  [Environment]::SetEnvironmentVariable('PATH', ((@($root) + $cleanUserPaths) -join ';'), 'User')
}
Write-Host "ffmpeg activated from $root"
