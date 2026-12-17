param(
  [string]$TargetRoot = 'I:/'
)
$ErrorActionPreference = 'Stop'
$names = @(
  '1.dep', '2.release', '3.guide', '4.work'
)
$homeLinkRoot = "$PSScriptRoot/7.home"
if (-not (Test-Path -LiteralPath $homeLinkRoot -PathType Container)) {
  Write-Host "Creating link directory: $homeLinkRoot"
  New-Item -ItemType Directory -Path $homeLinkRoot -Force | Out-Null
}
$linkRoots = @((Resolve-Path '~').Path, $homeLinkRoot)
foreach ($name in $names) {
  $target = Join-Path $TargetRoot $name
  if (-not (Test-Path -LiteralPath $target -PathType Container)) {
    Write-Host "Creating target directory: $target"
    New-Item -ItemType Directory -Path $target -Force | Out-Null
  }
  $resolvedTarget = (Resolve-Path -LiteralPath $target).Path
  foreach ($linkRoot in $linkRoots) {
    $link = "$linkRoot/$name"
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
    Write-Host "Created junction: $link -> $resolvedTarget"
  }
}
