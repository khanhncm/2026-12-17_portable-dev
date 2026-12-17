Get-ChildItem -Path "$PSScriptRoot/*/*.activate.ps1" |
  Sort-Object FullName |
  ForEach-Object {
    Write-Host "Running $($_.FullName)"
    & $_.FullName
  }
