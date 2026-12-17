$ErrorActionPreference = "Stop"
$installDir = (Resolve-Path '~/z/9.ghidra/slop/install/latest' -ErrorAction Stop).Path -replace '\\', '/'
$supportDir = "$installDir/support"
$ghidraRun = "$installDir/ghidraRun.bat"
$headlessBat = "$supportDir/analyzeHeadless.bat"
if (-not (Test-Path $ghidraRun)) {
  throw "ghidraRun.bat not found at $ghidraRun"
}
if (-not (Test-Path $headlessBat)) {
  throw "analyzeHeadless.bat not found at $headlessBat"
}
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$entries = if ($userPath) { $userPath -split ";" | Where-Object { $_ } } else { @() }
$added = $false
foreach ($dir in @($installDir, $supportDir)) {
  $norm = $dir.TrimEnd("/", "\")
  if ($entries | Where-Object { $_.TrimEnd("/", "\") -ieq $norm }) {
    Write-Host "Already in User PATH: $dir"
  } else {
    Write-Host "Adding $dir to permanent User PATH..."
    $entries = @($entries) + $dir
    $added = $true
  }
  if (-not (($env:Path -split ";") | Where-Object { $_.TrimEnd("/", "\") -ieq $norm })) {
    $env:Path = "$env:Path;$dir"
    Write-Host "Updated current session PATH: $dir"
  }
}
if ($added) {
  [Environment]::SetEnvironmentVariable("Path", ($entries -join ";"), "User")
  Write-Host "Saved permanent User PATH."
}
Write-Host "Done! Ghidra and headless are activated."
