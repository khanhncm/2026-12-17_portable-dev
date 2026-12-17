param(
  [string]$InstallDir = '~/z/10.agy/slop/install/latest/bin',
  [switch]$PersistUserEnv = $true
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path "$InstallDir/agy.exe")) {
  throw "agy.exe not found in $InstallDir"
}
$root = (Resolve-Path $InstallDir).Path -replace '\\', '/'
Write-Host "Activating agy from $root..."
$currentPaths = $env:PATH -split ';' | Where-Object { $_ -and ($_ -ne $root) }
$env:PATH = (@($root) + $currentPaths) -join ';'
if ($PersistUserEnv) {
  $userPath = [Environment]::GetEnvironmentVariable('PATH', 'User')
  $cleanUserPaths = @($userPath -split ';' | Where-Object { $_ -and ($_ -ne $root) })
  [Environment]::SetEnvironmentVariable('PATH', ((@($root) + $cleanUserPaths) -join ';'), 'User')
}
Write-Host "agy activated from $root"
