param(
  [string[]]$Cmds = @(
    '7z', 'pwsh', 'ffmpeg', 'gh', 'rg', 'fd', 'dotnet',
    'java', 'javac', 'rustc', 'cargo', 
    'uv', 'uvx', 'python',
    'ghidrarun', 'analyzeHeadless', 
    'blender',
    'git', 'node', 'npm'
  )
)
$ErrorActionPreference = 'Stop'
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add("Checking $($Cmds.Count) commands...")
Write-Host $lines[-1]
$missing = 0
$homePattern = [regex]::Escape(($HOME -replace '\\', '/'))
foreach ($cmd in $Cmds) {
  $found = Get-Command $cmd -ErrorAction SilentlyContinue
  if (-not $found) {
    $missing++
    $line = "$cmd`tMISSING"
    $lines.Add($line)
    Write-Host $line
    continue
  }
  $raw = $found.Source ?? $found.Path ?? $found.Definition
  $path = ($raw -replace '\\', '/') -replace $homePattern, '~'
  $line = "$cmd`t$path"
  $lines.Add($line)
  Write-Host $line
}
New-Item -ItemType Directory -Force -Path 'slop' | Out-Null
Set-Content -Path 'slop/cmd-path.txt' -Value $lines -Encoding utf8
if ($missing -gt 0) {
  throw "Missing $missing command(s)"
}
Write-Host 'All commands found.'
