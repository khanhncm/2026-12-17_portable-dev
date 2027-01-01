param(
  [string]$Url = "https://static.rust-lang.org/rustup/dist/x86_64-pc-windows-gnu/rustup-init.exe",
  [string]$Toolchain = "stable"
)
$ErrorActionPreference = "Stop"
$SlopDir = "$PSScriptRoot/slop/install/latest"
$ExePath = "$SlopDir/rustup-init.exe"
$env:RUSTUP_HOME = "$SlopDir/rustup"
$env:CARGO_HOME = "$SlopDir/cargo"
if (-not (Test-Path $SlopDir)) {
  New-Item -ItemType Directory -Path $SlopDir -Force | Out-Null
}
if (-not (Test-Path $ExePath)) {
  Write-Host "Downloading rustup-init.exe..."
  Invoke-WebRequest -Uri $Url -OutFile $ExePath
} else {
  Write-Host "Skipping download: rustup-init.exe already exists."
}
Write-Host "Installing Rust ($Toolchain) into $SlopDir..."
& $ExePath -y --default-host x86_64-pc-windows-gnu --default-toolchain $Toolchain --no-modify-path # must --default-host x86_64-pc-windows-gnu
if ($LASTEXITCODE -ne 0) {
  throw "rustup-init.exe failed with exit code $LASTEXITCODE"
}
Write-Host "Rust installation complete."
