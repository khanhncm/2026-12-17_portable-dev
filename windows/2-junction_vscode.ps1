$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/=/z/0-boot.ps1"
$cfg = Get-ZBoot -BootDir "$PSScriptRoot/=/z"
$zHome = $cfg.z_home
$junctions = $cfg.vscode_junctions
foreach ($entry in $junctions.GetEnumerator()) {
  $link = "$PSScriptRoot/$($entry.Key)"
  $target = "$zHome/$($entry.Value)"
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
