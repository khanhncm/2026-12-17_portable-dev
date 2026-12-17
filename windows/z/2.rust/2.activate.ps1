param( # activate rust for user me
  [string]$SlopDir = '~/z/2.rust/slop/install/latest', # Default Rust install folder
  [switch]$PersistUserEnv = $true # Persists to Windows User registry by default; pass -PersistUserEnv:$false for session-only
)
$ErrorActionPreference = 'Stop' # Exit immediately on any error
$slop = (Resolve-Path $SlopDir).Path -replace '\\', '/' # Resolve to absolute path
$rustup = "$slop/rustup"
$cargo = "$slop/cargo"
$cargoBin = "$cargo/bin"
if (-not (Test-Path $rustup)) { throw "Missing rustup dir: $rustup" } # Verify rustup dir exists
if (-not (Test-Path $cargo)) { throw "Missing cargo dir: $cargo" } # Verify cargo dir exists
$envVars = @{
  'RUSTUP_HOME' = $rustup
  'CARGO_HOME'  = $cargo
}
# 1. Apply to current PowerShell session immediately
foreach ($kvp in $envVars.GetEnumerator()) {
  Set-Item -Path "Env:$($kvp.Key)" -Value $kvp.Value
}
$currentPaths = $env:PATH -split ';' | Where-Object { $_ -and ($_ -ne $cargoBin) }
$env:PATH = (@($cargoBin) + $currentPaths) -join ';'
# 2. Optionally persist to Windows User Environment
if ($PersistUserEnv) {
  # Clean previous User CARGO_HOME\bin from User PATH before adding
  $oldCargo = [Environment]::GetEnvironmentVariable('CARGO_HOME', 'User') # Read existing User CARGO_HOME
  $oldCargoBin = if ($oldCargo) { "$($oldCargo -replace '\\', '/')/bin" } else { $null }
  $toRemove = @($cargoBin, $oldCargoBin) | Where-Object { $_ } | Select-Object -Unique # Collect non-empty unique paths to remove
  $userPath = [Environment]::GetEnvironmentVariable('PATH', 'User') # Read existing User PATH
  $cleanUserPaths = @($userPath -split ';' | Where-Object { $_ -and ($toRemove -notcontains $_) }) # Split and filter out empty/old/duplicate entries
  [Environment]::SetEnvironmentVariable('PATH', ((@($cargoBin) + $cleanUserPaths) -join ';'), 'User') # Prepend $cargoBin and save to User PATH
  foreach ($kvp in $envVars.GetEnumerator()) {
    [Environment]::SetEnvironmentVariable($kvp.Key, $kvp.Value, 'User')
  }
}
Write-Host "rust cargo activated from $slop"
<#
rustc --version
cargo --version
rustup --version
gcm cargo | ft -wrap
#>
