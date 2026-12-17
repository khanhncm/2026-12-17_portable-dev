param(
  [string]$Pattern = 'dotnet'
)
$ErrorActionPreference = 'Stop'
$vars = @(
  'DOTNET_ROOT',
  'DOTNET_CLI_HOME',
  'DOTNET_CLI_TELEMETRY_OPTOUT',
  'DOTNET_SKIP_FIRST_TIME_EXPERIENCE',
  'DOTNET_NOLOGO',
  'DOTNET_MULTILEVEL_LOOKUP',
  'NUGET_PACKAGES',
  'NUGET_HTTP_CACHE_PATH',
  'NUGET_PLUGINS_CACHE_PATH',
  'NUGET_SCRATCH'
)
Write-Host 'Removing dotnet User env vars...'
foreach ($v in $vars) {
  [Environment]::SetEnvironmentVariable($v, $null, 'User')
  Remove-Item -Path "Env:$v" -ErrorAction SilentlyContinue
}
Write-Host 'Purging dotnet entries from User Path...'
$current = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = [string]::IsNullOrWhiteSpace($current) ? @() : ($current -split ';' | Where-Object { $_ })
$removed = @($entries | Where-Object { $_ -match $Pattern })
if ($removed.Count -eq 0) {
  Write-Host 'no matching dotnet paths in User Path'
  return
}
$kept = @($entries | Where-Object { $_ -notmatch $Pattern })
[Environment]::SetEnvironmentVariable('Path', ($kept -join ';'), 'User')
$env:Path = ($env:Path -split ';' | Where-Object { $_ -and ($_ -notmatch $Pattern) }) -join ';'
Write-Host "removed from User Path: $($removed -join ';')"
