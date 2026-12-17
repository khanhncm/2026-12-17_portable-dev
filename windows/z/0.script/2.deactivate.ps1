param(
  [string]$Pattern = '0\.script'
)
$ErrorActionPreference = 'Stop'
$current = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = [string]::IsNullOrWhiteSpace($current) ? @() : ($current -split ';' | Where-Object { $_ })
$removed = @($entries | Where-Object { $_ -match $Pattern })
if ($removed.Count -eq 0) {
  Write-Host 'no matching paths in User Path'
  return
}
$kept = @($entries | Where-Object { $_ -notmatch $Pattern })
[Environment]::SetEnvironmentVariable('Path', ($kept -join ';'), 'User')
$env:Path = ($env:Path -split ';' | Where-Object { $_ -and ($_ -notmatch $Pattern) }) -join ';'
Write-Host "removed from User Path: $($removed -join ';')"
