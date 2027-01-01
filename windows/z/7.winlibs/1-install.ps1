param(
  [string]$ApiUrl = 'https://api.github.com/repos/brechtsanders/winlibs_mingw/releases/latest',
  [string]$Pattern = 'x86_64-posix-seh-gcc-[^-]+-mingw-w64ucrt-.*\.7z$',
  [string]$OutDir = 'slop/install/latest'
)
$ErrorActionPreference = 'Stop'
$target = if ([IO.Path]::IsPathRooted($OutDir)) { $OutDir -replace '\\', '/' } else { "$($PSScriptRoot -replace '\\', '/')/$OutDir" }
New-Item -ItemType Directory -Force -Path $target | Out-Null
$dest = (Resolve-Path $target).Path -replace '\\', '/'
Write-Host "Fetching release metadata from $ApiUrl"
$release = Invoke-RestMethod -Uri $ApiUrl -Headers @{ 'User-Agent' = 'pwsh' }
$asset = $release.assets | Where-Object { $_.name -match $Pattern } | Select-Object -First 1
if (-not $asset) { throw "No asset matching '$Pattern'" }
$archive = "$dest/$($asset.name)"
Write-Host "Downloading $($asset.name) to $dest"
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $archive
Write-Host "Extracting $($asset.name)"
7z x $archive "-o$dest" -y | Out-Null
if ($LASTEXITCODE -ne 0) { throw "7z failed with exit code $LASTEXITCODE" }
Write-Host "Installed $($asset.name) to $dest"
