function Get-ZBoot {
  param(
    [string]$BootDir = $PSScriptRoot
  )
  $defaultPath = "$BootDir/boot_default.psd1"
  if (-not (Test-Path -LiteralPath $defaultPath)) {
    throw "Missing boot default config: $defaultPath"
  }
  $cfg = Import-PowerShellDataFile -LiteralPath $defaultPath
  $userPath = "$BootDir/boot_user.psd1"
  if (Test-Path -LiteralPath $userPath) {
    $userCfg = Import-PowerShellDataFile -LiteralPath $userPath
    foreach ($key in $userCfg.Keys) {
      $cfg[$key] = $userCfg[$key]
    }
  }
  $rawRoot = if ($cfg.z_root) { $cfg.z_root } else { '.' }
  $candidate = if ($rawRoot -match '^([a-zA-Z]:|[/\\]|~)') { $rawRoot } else { "$BootDir/$rawRoot" }
  $cfg.z_home = (Resolve-Path -LiteralPath $candidate).Path -replace '\\', '/'
  return $cfg
}
function Get-ZToolNames {
  param(
    [hashtable]$Tools = @{},
    [string[]]$Filter = @()
  )
  $sorted = @($Tools.Keys | Sort-Object { if ($_ -match '^(\d+)') { [int]$Matches[1] } else { 999999 } }, { $_ })
  if ($Filter.Count -eq 0) {
    return $sorted
  }
  $resolved = [System.Collections.Generic.List[string]]::new()
  foreach ($f in $Filter) {
    $hit = $sorted | Where-Object { $_ -ieq $f -or ($_ -replace '^\d+\.', '') -ieq $f } | Select-Object -First 1
    if (-not $hit) {
      throw "Unknown tool: $f"
    }
    $resolved.Add($hit)
  }
  return @($resolved)
}
