param(
  [string[]]$Tool = @(),
  [switch]$PersistUserEnv = $true
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/0-boot.ps1"
$cfg = Get-ZBoot -BootDir $PSScriptRoot
$zHome = $cfg.z_home
$allMode = $Tool.Count -eq 0
$selectedNames = Get-ZToolNames -Tools $cfg.tools -Filter $Tool
Write-Host "Deactivating $($selectedNames.Count) tool(s)..."
$removePaths = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$removeEnvs = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($name in $selectedNames) {
  $spec = $cfg.tools[$name]
  foreach ($rel in @($spec.bins)) {
    [void]$removePaths.Add(("$zHome/$rel" -replace '\\', '/').TrimEnd('/'))
    [void]$removePaths.Add(("%Z_HOME%/$rel" -replace '\\', '/').TrimEnd('/'))
  }
  if ($spec.env) {
    foreach ($key in $spec.env.Keys) {
      [void]$removeEnvs.Add($key)
    }
  }
  Write-Host "Deactivated $name"
}
$curParts = @($env:PATH -split ';' | Where-Object { $_ -and -not $removePaths.Contains(($_ -replace '\\', '/').TrimEnd('/')) })
$env:PATH = $curParts -join ';'
foreach ($key in $removeEnvs) {
  Remove-Item -Path "Env:$key" -ErrorAction SilentlyContinue
}
if ($allMode) {
  Remove-Item -Path 'Env:Z_HOME' -ErrorAction SilentlyContinue
}
if ($PersistUserEnv) {
  $regKey = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
  try {
    $rawUserPath = [string]$regKey.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
    $cleanUser = @($rawUserPath -split ';' | Where-Object { $_ -and -not $removePaths.Contains(($_ -replace '\\', '/').TrimEnd('/')) })
    $regKey.SetValue('Path', ($cleanUser -join ';'), [Microsoft.Win32.RegistryValueKind]::ExpandString)
    foreach ($key in $removeEnvs) {
      if ($null -ne $regKey.GetValue($key)) {
        $regKey.DeleteValue($key)
      }
    }
  } finally {
    $regKey.Close()
  }
  if ($allMode) {
    [Environment]::SetEnvironmentVariable('Z_HOME', $null, 'User')
  } else {
    [Environment]::SetEnvironmentVariable('Z_HOME', $zHome, 'User')
  }
  Write-Host 'Updated User environment.'
}
Write-Host 'Deactivation complete.'
