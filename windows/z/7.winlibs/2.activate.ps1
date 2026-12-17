param(
  [string]$BinDir = '~/z/7.winlibs/slop/install/latest/mingw64/bin'
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path $BinDir)) { throw "Missing bin directory: $BinDir" }
$bin = (Resolve-Path $BinDir).Path -replace '\\', '/'
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$parts = @($userPath -split ';' | Where-Object { $_ })
if ($parts -contains $bin) {
  Write-Host "Already in User PATH: $bin"
  return
}
$newPath = (@($bin) + $parts) -join ';'
[Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
Write-Host "Added winlib mingw64 to User PATH: $bin"
