$ErrorActionPreference = 'Stop'
$jdkHome = (Resolve-Path '~/z/8.java/slop/install/latest' -ErrorAction Stop).Path -replace '\\', '/'
$jdkBin = "$jdkHome/bin"
$javaExe = "$jdkBin/java.exe"
Write-Host "Checking JDK at $jdkHome..."
if (-not (Test-Path $javaExe)) {
  throw "JDK not found at $javaExe. Run 1.install.ps1 first."
}
Write-Host "Setting user JAVA_HOME to $jdkHome..."
[Environment]::SetEnvironmentVariable('JAVA_HOME', $jdkHome, 'User')
$env:JAVA_HOME = $jdkHome
Write-Host "Updating user Path..."
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = @()
if ($userPath) {
  $entries = $userPath -split ';' | Where-Object { $_ -ne '' }
}
$normBin = $jdkBin.TrimEnd('/', '\').ToLowerInvariant()
$hasBin = $entries | Where-Object { $_.TrimEnd('/', '\').ToLowerInvariant() -eq $normBin }
if ($hasBin) {
  Write-Host "User Path already contains $jdkBin"
} else {
  $newPath = ($entries + $jdkBin) -join ';'
  [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
  Write-Host "Added $jdkBin to user Path"
}
if (($env:Path -split ';') -notcontains $jdkBin) {
  $env:Path = "$env:Path;$jdkBin"
}
Write-Host "Done. JAVA_HOME=$jdkHome"