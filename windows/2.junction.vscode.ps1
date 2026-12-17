$ErrorActionPreference = 'Stop'
$junctions = @{
  '2.vscode'  = "z/13.vscode/slop/install/latest/data/user-data/User"
  '6.insider' = "z/12.insider/slop/install/latest/data/user-data/User"
}
foreach ($entry in $junctions.GetEnumerator()) {
  $link = "$PSScriptRoot/$($entry.Key)"
  $target = "$PSScriptRoot/$($entry.value)"
  if (-not (Test-Path -LiteralPath $target -PathType Container)) {
    Write-Host "Creating target directory: $target"
    New-Item -ItemType Directory -Path $target -Force | Out-Null
  }
  $resolvedTarget = (Resolve-Path -LiteralPath $target).Path
  $item = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
  if ($item -and -not $item.LinkType) {
    throw "Path already exists and is a file or folder: $link"
  }
  if ($item -and $item.LinkType -eq 'Junction' -and $item.Target -eq $resolvedTarget) {
    Write-Host "Junction already exists: $link -> $resolvedTarget"
    continue
  }
  if ($item) {
    Write-Host "Removing non-matching link: $link"
    Remove-Item -LiteralPath $link -Force
  }
  Write-Host "Creating junction: $link -> $resolvedTarget"
  New-Item -ItemType Junction -Path $link -Target $resolvedTarget | Out-Null
}
