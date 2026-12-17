param(
  [string]$Pattern = 'rust|cargo'
)
$ErrorActionPreference = 'Stop'
$vars = @('RUSTUP_HOME', 'CARGO_HOME')
Write-Host 'Removing rust User env vars...'
foreach ($v in $vars) {
  [Environment]::SetEnvironmentVariable($v, $null, 'User')
  Remove-Item -Path "Env:$v" -ErrorAction SilentlyContinue
}
Write-Host 'Purging rust entries from User Path...'
$current = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = [string]::IsNullOrWhiteSpace($current) ? @() : ($current -split ';' | Where-Object { $_ })
$removed = @($entries | Where-Object { $_ -match $Pattern })
if ($removed.Count -eq 0) {
  Write-Host 'no matching rust paths in User Path'
  return
}
$kept = @($entries | Where-Object { $_ -notmatch $Pattern })
[Environment]::SetEnvironmentVariable('Path', ($kept -join ';'), 'User')
$env:Path = ($env:Path -split ';' | Where-Object { $_ -and ($_ -notmatch $Pattern) }) -join ';'
Write-Host "removed from User Path: $($removed -join ';')"
