param(
  [string]$InstallDir = '~/z/3.uv.python/slop/install/latest',
  [switch]$PersistUserEnv = $true # Persists to Windows User registry by default; pass -PersistUserEnv:$false for session-only
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path "$InstallDir/uv.exe")) {
  throw "uv.exe not found in $InstallDir"
}
$root = (Resolve-Path $InstallDir).Path -replace '\\', '/'
$baseDir = (Split-Path $root -Parent) -replace '\\', '/' # e.g., ~/z/3.uv.python/slop/install
$cacheDir     = "$baseDir/uv-cache" # Portable directories
$pythonDir    = "$baseDir/uv-python"
$toolDir      = "$baseDir/uv-tools"
$binDir       = "$baseDir/uv-bin"
@($cacheDir, $pythonDir, $toolDir, $binDir) | ForEach-Object {
  if (-not (Test-Path $_)) { New-Item -ItemType Directory -Path $_ -Force | Out-Null }
}
$envVars = @{ # Environment map for full isolation
  'UV_CACHE_DIR'          = $cacheDir
  'UV_PYTHON_INSTALL_DIR' = $pythonDir
  'UV_PYTHON_BIN_DIR'     = $binDir
  'UV_TOOL_DIR'           = $toolDir
  'UV_TOOL_BIN_DIR'       = $binDir
  'UV_PYTHON_PREFERENCE'  = 'only-managed'
}
# 1. Apply to current PowerShell session immediately
foreach ($kvp in $envVars.GetEnumerator()) {
  Set-Item -Path "Env:$($kvp.Key)" -Value $kvp.Value
}
$currentPaths = $env:PATH -split ';' | Where-Object { $_ -and ($_ -ne $root) -and ($_ -ne $binDir) }
$env:PATH = (@($root, $binDir) + $currentPaths) -join ';'
# 2. Optionally persist to Windows User Environment
if ($PersistUserEnv) {
  $oldBin = [Environment]::GetEnvironmentVariable('UV_TOOL_BIN_DIR', 'User')
  $toRemove = @($root, $binDir, $oldBin) | Where-Object { $_ } | Select-Object -Unique
  $userPath = [Environment]::GetEnvironmentVariable('PATH', 'User')
  $cleanUserPaths = @($userPath -split ';' | Where-Object { $_ -and ($toRemove -notcontains $_) })
  [Environment]::SetEnvironmentVariable('PATH', ((@($root, $binDir) + $cleanUserPaths) -join ';'), 'User')
  foreach ($kvp in $envVars.GetEnumerator()) {
    [Environment]::SetEnvironmentVariable($kvp.Key, $kvp.Value, 'User')
  }
}
Write-Host "uv python activated from $root"
