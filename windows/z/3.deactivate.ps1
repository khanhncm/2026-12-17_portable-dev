$ErrorActionPreference = 'Stop'
Get-ChildItem -Path "$PSScriptRoot/*/*.deactivate.ps1" |
  Sort-Object FullName |
  ForEach-Object {
    Write-Host "Running $($_.FullName)"
    & $_.FullName
  }
