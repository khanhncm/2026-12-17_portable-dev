param(
  [string]$Pattern = 'uv|python'
)
$ErrorActionPreference = 'Stop'
$vars = @(
  'UV_CACHE_DIR',
  'UV_PYTHON_INSTALL_DIR',
  'UV_PYTHON_BIN_DIR',
  'UV_TOOL_DIR',
  'UV_TOOL_BIN_DIR',
  'UV_PYTHON_PREFERENCE'
)
Write-Host 'Removing uv User env vars...'
foreach ($v in $vars) {
  [Environment]::SetEnvironmentVariable($v, $null, 'User')
  Remove-Item -Path "Env:$v" -ErrorAction SilentlyContinue
}
Write-Host 'Purging uv entries from User Path...'
$current = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = [string]::IsNullOrWhiteSpace($current) ? @() : ($current -split ';' | Where-Object { $_ })
$removed = @($entries | Where-Object { $_ -match $Pattern })
if ($removed.Count -eq 0) {
  Write-Host 'no matching uv paths in User Path'
  return
}
$kept = @($entries | Where-Object { $_ -notmatch $Pattern })
[Environment]::SetEnvironmentVariable('Path', ($kept -join ';'), 'User')
$env:Path = ($env:Path -split ';' | Where-Object { $_ -and ($_ -notmatch $Pattern) }) -join ';'
Write-Host "removed from User Path: $($removed -join ';')"
