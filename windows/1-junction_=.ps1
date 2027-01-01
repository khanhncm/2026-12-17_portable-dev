param(
  [string[]]$TargetRoots = @()
)
$ErrorActionPreference = 'Stop'
$bootDir = "$PSScriptRoot/=/z"
if (-not (Test-Path -LiteralPath "$bootDir/0-boot.ps1")) {
  $bootDir = "$PSScriptRoot/../z"
}
. "$bootDir/0-boot.ps1"
if (-not $TargetRoots -or $TargetRoots.Count -eq 0) {
  $cfg = Get-ZBoot -BootDir $bootDir
  $TargetRoots = @($cfg.root_links)
}
if (-not $TargetRoots -or $TargetRoots.Count -eq 0) {
  throw 'TargetRoots cannot be empty'
}
$homeRoot = (Resolve-Path '~').Path -replace '\\', '/'
$localRoot = $PSScriptRoot -replace '\\', '/'
foreach ($targetRoot in $TargetRoots) {
  if ([string]::IsNullOrWhiteSpace($targetRoot)) {
    throw 'TargetRoot entry cannot be empty'
  }
  $target = (($targetRoot -replace '^~(?=[/\\]|$)', $homeRoot) -replace '\\', '/').TrimEnd('/')
  $name = Split-Path -Path $target -Leaf
  if ([string]::IsNullOrWhiteSpace($name)) {
    throw "TargetRoot must have a folder name: $targetRoot"
  }
  if (-not (Test-Path -LiteralPath $target -PathType Container)) {
    Write-Host "Creating target directory: $target"
    New-Item -ItemType Directory -Path $target -Force | Out-Null
  }
  $resolvedTarget = (Resolve-Path -LiteralPath $target).Path -replace '\\', '/'
  $links = @("$homeRoot/$name", "$localRoot/$name")
  foreach ($link in $links) {
    if ($link -ieq $resolvedTarget) {
      Write-Host "Skipping self link: $link"
      continue
    }
    $item = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
    if ($item -and -not $item.LinkType) {
      throw "Path already exists and is a file or folder: $link"
    }
    $itemTarget = ''
    if ($item -and $item.Target) {
      $itemTarget = (@($item.Target)[0] -replace '\\', '/').TrimEnd('/')
    }
    if ($item -and $item.LinkType -eq 'Junction' -and $itemTarget -ieq $resolvedTarget) {
      Write-Host "Junction already exists: $link -> $resolvedTarget"
      continue
    }
    if ($item) {
      Write-Host "Removing non-matching link: $link"
      [System.IO.Directory]::Delete($link)
    }
    Write-Host "Creating junction: $link -> $resolvedTarget"
    New-Item -ItemType Junction -Path $link -Target $resolvedTarget | Out-Null
    Write-Host "Created junction: $link -> $resolvedTarget"
  }
}
