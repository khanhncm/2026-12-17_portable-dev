param(
  [string[]]$Cmds = @()
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/0-boot.ps1"
if ($Cmds.Count -eq 0) {
  $cfg = Get-ZBoot -BootDir $PSScriptRoot
  $list = [System.Collections.Generic.List[string]]::new()
  foreach ($name in (Get-ZToolNames -Tools $cfg.tools)) {
    foreach ($c in @($cfg.tools[$name].cmds)) {
      if ($c) { $list.Add($c) }
    }
  }
  foreach ($c in @($cfg.system_cmds)) {
    if ($c) { $list.Add($c) }
  }
  $Cmds = @($list | Select-Object -Unique)
}
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add("Checking $($Cmds.Count) commands...")
Write-Host $lines[-1]
$missing = 0
$homePattern = [regex]::Escape(($HOME -replace '\\', '/'))
foreach ($cmd in $Cmds) {
  $found = Get-Command $cmd -ErrorAction SilentlyContinue
  if (-not $found) {
    $missing++
    $line = "$cmd`tMISSING"
    $lines.Add($line)
    Write-Host $line
    continue
  }
  $raw = $found.Source ?? $found.Path ?? $found.Definition
  $path = ($raw -replace '\\', '/') -replace $homePattern, '~'
  $line = "$cmd`t$path"
  $lines.Add($line)
  Write-Host $line
}
New-Item -ItemType Directory -Force -Path "$PSScriptRoot/slop" | Out-Null
Set-Content -LiteralPath "$PSScriptRoot/slop/cmd-path.txt" -Value $lines -Encoding utf8
if ($missing -gt 0) {
  throw "Missing $missing command(s)"
}
Write-Host 'All commands found.'
