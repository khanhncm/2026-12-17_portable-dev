---
name: fetch-github-release
description: Download and extract GitHub release assets into ~/=read/2.release/ using 7z with version.txt and note.md index.
---
# Fetch GitHub Release

Download GitHub release assets into `~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>` using Windows 11 `pwsh 7+`, extract `.zip`, `.7z`, `.rar`, and `.tar.gz` archives using `7z` only (fail-fast, no fallbacks), record provenance in `version.txt`, and keep `~/=read/2.release/note.md` in sync.

## Steps

### 1. Resolve Release and Asset Metadata

1. Parse `<owner>` and `<repo>` from the GitHub URL (strip `.git` or trailing paths) and convert both to lowercase.
2. Determine the target release tag and asset:
   - If a direct asset URL (`/releases/download/<tag>/<filename>`) is given, extract `<tag>` and `<filename>`, and query `https://api.github.com/repos/<owner>/<repo>/releases/tags/<tag>` for release metadata.
   - If a tag URL (`/releases/tag/<tag>`) or specific version is given, query `https://api.github.com/repos/<owner>/<repo>/releases/tags/<tag>`.
   - Otherwise, query `https://api.github.com/repos/<owner>/<repo>/releases/latest` (or `/releases` if only pre-releases exist).
3. Select the asset from the release's `assets` array:
   - Match the explicit filename or platform/architecture requested by the user.
   - If multiple assets exist and the choice is ambiguous, list the available asset names and ask the user which one to download before proceeding.
4. Resolve the 40-character commit SHA for `<tag>` via `https://api.github.com/repos/<owner>/<repo>/git/ref/tags/<tag>` (if `.object.type` is `"tag"`, dereference `.object.url` to read `.object.sha`).

### 2. Determine the Target Directory

1. Derive `<asset>` from the asset filename (check compound extensions first):
   - If the filename ends with `.tar.gz`, `.zip`, `.7z`, or `.rar` (case-insensitive), strip that archive extension to form `<asset>`.
   - Otherwise, keep the full asset filename as `<asset>`.
2. List `~/=read/2.release/` (or the matching category subfolder; create it with `New-Item -ItemType Directory -Force` if missing):
   - If a directory matching `*.<owner>.<repo>.<asset>` already exists, reuse its existing `<N>` (update mode). Confirm before overwriting if the user did not ask to update.
   - Otherwise, use the index `#` explicitly specified by the user, or auto-assign `max(existing N) + 1` (starting at `1` if the folder is empty).
3. Set the target path to `~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>`.

### 3. Download and Extract (`7z` Only, Fail-Fast)

Use `pwsh 7+` with `$ErrorActionPreference = 'Stop'`, `$PSNativeCommandUseErrorActionPreference = $true`, and `/` paths:

1. Download the release asset to a temp folder under `$env:TEMP` (fail fast on HTTP errors):

```pwsh
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$homeDir = $HOME -replace '\\', '/'
$tmpDir = "$($env:TEMP -replace '\\', '/')/fetch_github_release"
$dst = "$homeDir/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>"
$tmpFile = "$tmpDir/<filename>"
New-Item -ItemType Directory -Force $tmpDir | Out-Null
curl -fsSL "<browser_download_url>" -o $tmpFile
```

2. Create or clean the target directory (when updating, remove old extracted contents first so stale files do not remain):

```pwsh
if (Test-Path -LiteralPath $dst) {
  Remove-Item -LiteralPath $dst -Recurse -Force
}
New-Item -ItemType Directory -Force $dst | Out-Null
```

3. Handle the downloaded file based on its extension (case-insensitive), using `7z` exclusively and failing fast on any non-zero exit code (never fall back to `Expand-Archive`, `tar`, `gzip`, `unzip`, `unrar`, `unar`, `bsdtar`, or Python archive modules):
   - **`.zip`, `.7z`, or `.rar`**:

```pwsh
7z x $tmpFile "-o$dst" -y
```

   - **`.tar.gz`**: Decompress `.gz` to `$tmpDir` first, then extract the inner `.tar` into `$dst` using `7z` in two fail-fast steps (avoiding PowerShell pipeline re-encoding of binary streams):

```pwsh
$tarDir = "$tmpDir/tar"
if (Test-Path -LiteralPath $tarDir) {
  Remove-Item -LiteralPath $tarDir -Recurse -Force
}
New-Item -ItemType Directory -Force $tarDir | Out-Null
7z x $tmpFile "-o$tarDir" -y
$tarFile = (Get-ChildItem -LiteralPath $tarDir -Filter '*.tar' | Select-Object -First 1).FullName -replace '\\', '/'
if (-not $tarFile) {
  throw "missing inner tar after decompressing: $tmpFile"
}
7z x $tarFile "-o$dst" -y
```

   - **All other extensions**: Do not extract; move `$tmpFile` directly into `$dst`:

```pwsh
Move-Item -LiteralPath $tmpFile -Destination "$dst/<filename>" -Force
```

4. Clean up `$tmpDir` after extraction succeeds:

```pwsh
if (Test-Path -LiteralPath $tmpDir) {
  Remove-Item -LiteralPath $tmpDir -Recurse -Force
}
```

### 4. Write `version.txt`

Write `~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>/version.txt` with LF (`\n`) line endings and exactly 4 lines:

```text
https://github.com/<owner>/<repo>/releases/tag/<tag>
<full-40-char-commit-sha>
version <version>
Downloaded from GitHub Release (<browser_download_url>).
```

Use the release version string from `tag_name` on line 3.

### 5. Update `note.md`

Maintain `~/=read/2.release/note.md` as the master index of downloaded releases:

1. Create `~/=read/2.release/note.md` if it does not exist.
2. Group entries under `# <category>` headings matching each subfolder name (e.g., `# unreal-engine`), or list root-level entries under a top-level section / `# root` if uncategorized.
3. For a newly added release, append `<N>. https://github.com/<owner>/<repo>` (matching the folder's numeric prefix `<N>`) under its `# <category>` heading (creating the heading if missing).
4. On update mode, verify the entry is already present without duplicating it.

### 6. Verify

Run a quick check before reporting completion:

```pwsh
Get-ChildItem -Force $dst
Get-Content -Raw "$dst/version.txt"
Get-Content -Raw "$homeDir/=read/2.release/note.md"
```

Confirm the target directory contains the extracted contents (or downloaded asset file), `version.txt` has all 4 lines populated, and `note.md` lists the release under the right heading.

## Gotchas

- **7z only, fail-fast**: Use `7z` exclusively for `.zip`, `.7z`, `.rar`, and `.tar.gz` extraction. Never fall back to `Expand-Archive`, `tar`, `gzip`, `unzip`, `unrar`, `unar`, `bsdtar`, `py7zr`, or `zipfile`. If `7z` is missing or exits non-zero, abort immediately and report the error.
- **GitHub API rate limits**: Unauthenticated requests to `api.github.com` are limited to 60 per hour per IP. If `$env:GITHUB_TOKEN` or `$env:GH_TOKEN` is set, pass `-H "Authorization: Bearer $($env:GITHUB_TOKEN ?? $env:GH_TOKEN)"` to `curl`.
- **Non-archive assets**: Only extract `.zip`, `.7z`, `.rar`, and `.tar.gz` files. Leave `.tar.xz`, `.tar.zst`, `.exe`, `.deb`, `.AppImage`, or raw binaries unextracted inside `~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>/`.
