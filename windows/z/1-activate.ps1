param(
  [string[]]$Tool = @(),
  [switch]$PersistUserEnv = $true
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/0-boot.ps1"
$cfg = Get-ZBoot -BootDir $PSScriptRoot
$zHome = $cfg.z_home
$selectedNames = Get-ZToolNames -Tools $cfg.tools -Filter $Tool
Write-Host "Activating $($selectedNames.Count) tool(s) from $zHome"
$env:Z_HOME = $zHome
$sessionBins = [System.Collections.Generic.List[string]]::new()
$legacyBins = [System.Collections.Generic.List[string]]::new()
$persistEnvs = [ordered]@{}
foreach ($name in $selectedNames) {
  $spec = $cfg.tools[$name]
  foreach ($rel in @($spec.verify)) {
    $full = "$zHome/$rel"
    if (-not (Test-Path -LiteralPath $full)) {
      throw "[$name] Missing required path: $full"
    }
  }
  foreach ($rel in @($spec.ensure_dirs)) {
    $full = "$zHome/$rel"
    if (-not (Test-Path -LiteralPath $full)) {
      New-Item -ItemType Directory -Path $full -Force | Out-Null
    }
  }
  foreach ($rel in @($spec.bins)) {
    $sessionBins.Add("$zHome/$rel")
    $legacyBins.Add("%Z_HOME%/$rel")
  }
  if ($spec.env) {
    foreach ($kvp in $spec.env.GetEnumerator()) {
      $expanded = ([string]$kvp.Value) -replace '%Z_HOME%', $zHome
      Set-Item -Path "Env:$($kvp.Key)" -Value $expanded
      $persistEnvs[$kvp.Key] = $expanded
    }
  }
  Write-Host "Activated $name"
}
$normSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($p in $sessionBins) { [void]$normSet.Add($p.TrimEnd('/', '\')) }
$curParts = @($env:PATH -split ';' | Where-Object { $_ -and -not $normSet.Contains(($_ -replace '\\', '/').TrimEnd('/')) })
$env:PATH = (@($sessionBins) + $curParts) -join ';'
if ($PersistUserEnv) {
  $removeSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
  foreach ($p in $sessionBins) { [void]$removeSet.Add(($p -replace '\\', '/').TrimEnd('/')) }
  foreach ($p in $legacyBins) { [void]$removeSet.Add(($p -replace '\\', '/').TrimEnd('/')) }
  $statePath = "$PSScriptRoot/slop/active-state.json"
  if (Test-Path -LiteralPath $statePath) {
    $prev = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
    foreach ($p in @($prev.bins)) {
      if ($p) { [void]$removeSet.Add(($p -replace '\\', '/').TrimEnd('/')) }
    }
  }
  $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  $cleanUser = @($userPath -split ';' | Where-Object { $_ -and -not $removeSet.Contains(($_ -replace '\\', '/').TrimEnd('/')) })
  [Environment]::SetEnvironmentVariable('Path', ((@($sessionBins) + $cleanUser) -join ';'), 'User')
  foreach ($kvp in $persistEnvs.GetEnumerator()) {
    [Environment]::SetEnvironmentVariable($kvp.Key, $kvp.Value, 'User')
  }
  [Environment]::SetEnvironmentVariable('Z_HOME', $zHome, 'User')
  Write-Host "Persisted Z_HOME, $($sessionBins.Count) PATH entries, and $($persistEnvs.Count) env vars to User environment"
}
New-Item -ItemType Directory -Force -Path "$PSScriptRoot/slop" | Out-Null
@{
  z_home = $zHome
  tools = $selectedNames
  bins = @($sessionBins)
  env_keys = @($persistEnvs.Keys)
} | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath "$PSScriptRoot/slop/active-state.json" -Encoding utf8
Write-Host 'Activation complete.'
