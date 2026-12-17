param(
  [string]$InstallDir = "~/z/1.dotnet/slop/install/latest",
  [switch]$PersistUserEnv = $true # Persists to Windows User registry by default; pass -PersistUserEnv:$false for session-only
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path "$InstallDir/dotnet.exe")) {
  throw "dotnet.exe not found in $InstallDir"
}
$root = (Resolve-Path $InstallDir).Path -replace '\\', '/'
$baseDir = (Split-Path $root -Parent) -replace '\\', '/' # e.g., ~/z/1.dotnet/slop/install
# Portable directories
$cliHome      = "$baseDir/dotnet-home"
$nugetRoot    = "$baseDir/nuget"
$nugetPkgs    = "$nugetRoot/packages"
$httpCache    = "$nugetRoot/v3-cache"
$pluginsCache = "$nugetRoot/plugins-cache"
$tempCache    = "$nugetRoot/temp"
$toolsBin     = "$cliHome/.dotnet/tools"
# Ensure folders exist
@($cliHome, $nugetPkgs, $httpCache, $pluginsCache, $tempCache, $toolsBin) | ForEach-Object {
  if (-not (Test-Path $_)) { New-Item -ItemType Directory -Path $_ -Force | Out-Null }
}
# Environment map for full isolation
$envVars = @{
  'DOTNET_ROOT'                     = $root
  'DOTNET_CLI_HOME'                 = $cliHome      # Moves ~/.dotnet (tools, workloads, user-secrets)
  'DOTNET_CLI_TELEMETRY_OPTOUT'     = '1'           # Disables telemetry and telemetry lock files
  'DOTNET_SKIP_FIRST_TIME_EXPERIENCE' = '1'         # Skips first-run sentinel/extraction
  'DOTNET_NOLOGO'                   = '1'
  'DOTNET_MULTILEVEL_LOOKUP'        = '0'           # Prevents loading machine-wide SDKs/runtimes from C:\Program Files
  'NUGET_PACKAGES'                  = $nugetPkgs    # Global package cache
  'NUGET_HTTP_CACHE_PATH'           = $httpCache    # Replaces %LOCALAPPDATA%\NuGet\v3-cache
  'NUGET_PLUGINS_CACHE_PATH'        = $pluginsCache # Replaces %LOCALAPPDATA%\NuGet\plugins-cache
  'NUGET_SCRATCH'                   = $tempCache    # Replaces %TEMP%\NuGetScratch
}
# 1. Apply to current PowerShell session immediately
foreach ($kvp in $envVars.GetEnumerator()) {
  Set-Item -Path "Env:$($kvp.Key)" -Value $kvp.Value
}
$currentPaths = $env:PATH -split ';' | Where-Object { $_ -and ($_ -ne $root) -and ($_ -ne $toolsBin) }
$env:PATH = (@($root, $toolsBin) + $currentPaths) -join ';'
# 2. Optionally persist to Windows User Environment
if ($PersistUserEnv) {
  $oldRoot = [Environment]::GetEnvironmentVariable('DOTNET_ROOT', 'User')
  $oldHome = [Environment]::GetEnvironmentVariable('DOTNET_CLI_HOME', 'User')
  $oldTools = if ($oldHome) { "$($oldHome -replace '\\', '/')/.dotnet/tools" } else { $null }
  $toRemove = @($root, $toolsBin, $oldRoot, $oldTools) | Where-Object { $_ } | Select-Object -Unique
  $userPath = [Environment]::GetEnvironmentVariable('PATH', 'User')
  $cleanUserPaths = @($userPath -split ';' | Where-Object { $_ -and ($toRemove -notcontains $_) })
  [Environment]::SetEnvironmentVariable('PATH', ((@($root, $toolsBin) + $cleanUserPaths) -join ';'), 'User')
  foreach ($kvp in $envVars.GetEnumerator()) {
    [Environment]::SetEnvironmentVariable($kvp.Key, $kvp.Value, 'User')
  }
}
Write-Host "dotnet activated from $root"
<#
dotnet --version
gcm dotnet | ft -wrap
#>
