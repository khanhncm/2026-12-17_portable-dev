param(
  [string]$Pattern = 'winlibs'
)
$ErrorActionPreference = 'Stop'
Write-Host 'Purging winlibs entries from User Path...'
$current = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = [string]::IsNullOrWhiteSpace($current) ? @() : ($current -split ';' | Where-Object { $_ })
$removed = @($entries | Where-Object { $_ -match $Pattern })
if ($removed.Count -eq 0) {
  Write-Host 'no matching winlibs paths in User Path'
  return
}
$kept = @($entries | Where-Object { $_ -notmatch $Pattern })
[Environment]::SetEnvironmentVariable('Path', ($kept -join ';'), 'User')
$env:Path = ($env:Path -split ';' | Where-Object { $_ -and ($_ -notmatch $Pattern) }) -join ';'
Write-Host "removed from User Path: $($removed -join ';')"
