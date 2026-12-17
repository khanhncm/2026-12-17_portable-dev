param(
  [string[]]$Paths = @(
    "~/z/0.script/vet"
  )
)
Write-Host "adding script/vet"
$current = [Environment]::GetEnvironmentVariable("Path", "User")
$entries = if ([string]::IsNullOrWhiteSpace($current)) { @() } else { $current -split ";" | Where-Object { $_ } }
$added = @()
foreach ($p in $Paths) {
  $resolved = ((Resolve-Path $p -ErrorAction Stop).Path -replace '\\', '/').TrimEnd('/')
  $exists = $entries | Where-Object { ($_ -replace '\\', '/').TrimEnd('/') -ieq $resolved }
  if (-not $exists) {
    $entries += $resolved
    $added += $resolved
  }
}
if ($added.Count -eq 0) {
  Write-Host "all paths already in User Path"
  return
}
$newPath = $entries -join ";"
[Environment]::SetEnvironmentVariable("Path", $newPath, "User")
$env:Path = "$env:Path;$($added -join ';')"
Write-Host "added to User Path: $($added -join ';')"
# gcm z.align.--.ps1 | gc -Head 10