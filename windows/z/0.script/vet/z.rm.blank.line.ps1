$files = Get-ChildItem -Path "i:/setting/z" -Recurse -File | Where-Object { ($_.FullName -replace '\\', '/') -match '/vet/' }
foreach ($f in $files) {
  $lines = Get-Content -Path $f.FullName | Where-Object { $_ -match '\S' }
  $content = ($lines -join "`n") + "`n"
  [System.IO.File]::WriteAllText($f.FullName, $content, [System.Text.UTF8Encoding]::new($false))
  Write-Host "Formatted $($f.FullName)"
}