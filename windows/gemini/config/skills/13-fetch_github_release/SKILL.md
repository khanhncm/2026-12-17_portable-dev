---
name: fetch_github_release
description: Download and extract GitHub release assets into ~/=read/2.release/ using 7z with version.txt and note.md index.
---
# Fetch GitHub Release

Download GitHub release assets into `~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>`, extract `.zip`, `.7z`, `.rar`, and `.tar.gz` archives using `7z` only (fail-fast, no fallbacks), record provenance in `version.txt`, and keep `~/=read/2.release/note.md` in sync.

## When to Use

- The user asks to download, pull, or fetch a GitHub release asset into `~/=read/2.release/`.
- The user shares a GitHub release URL (`/releases`, `/releases/tag/<tag>`, or `/releases/download/<tag>/<asset>`) or repo URL requesting a release binary or archive.
- The user asks to update an existing `~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>` directory or refresh its `version.txt`.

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
2. List `~/=read/2.release/` (or the matching category subfolder; create it with `mkdir -p` if missing):
   - If a directory matching `*.<owner>.<repo>.<asset>` already exists, reuse its existing `<N>` (update mode). Confirm before overwriting if the user did not ask to update.
   - Otherwise, use the index `#` explicitly specified by the user, or auto-assign `max(existing N) + 1` (starting at `1` if the folder is empty).
3. Set the target path to `~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>`.

### 3. Download and Extract (`7z` Only, Fail-Fast)

1. Download the release asset to `/tmp/<filename>` (fail fast on HTTP errors):

```bash
curl -fsSL "<browser_download_url>" -o "/tmp/<filename>"
```

2. Create or clean the target directory `mkdir -p ~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>` (when updating, clear old extracted files first so stale files do not remain).
3. Handle the downloaded file based on its extension (case-insensitive), using `7z` exclusively and failing fast on any error (never fall back to `tar`, `gzip`, `unzip`, `unrar`, `unar`, `bsdtar`, or Python archive modules):
   - **`.zip`, `.7z`, or `.rar`**:

```bash
7z x "/tmp/<filename>" -o"$HOME/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>" -y
```

   - **`.tar.gz`**: Decompress the `.gz` stream and extract the inner `.tar` archive in one fail-fast `7z` pipeline:

```bash
set -o pipefail && 7z x "/tmp/<filename>" -so | 7z x -si -ttar -o"$HOME/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>" -y
```

   - **All other extensions**: Do not extract; move `/tmp/<filename>` directly to `~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>/<filename>`.

4. Remove `/tmp/<filename>` if it still exists after extraction.

### 4. Write `version.txt`

Write `~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>/version.txt` with exactly 4 lines:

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

```bash
ls -la ~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>/
cat ~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>/version.txt
cat ~/=read/2.release/note.md
```

Confirm the target directory contains the extracted contents (or downloaded asset file), `version.txt` has all 4 lines populated, and `note.md` lists the release under the right heading.

## Gotchas

- **7z only, fail-fast**: Use `7z` exclusively for `.zip`, `.7z`, `.rar`, and `.tar.gz` extraction. Never fall back to `tar`, `gzip`, `unzip`, `unrar`, `unar`, `bsdtar`, `py7zr`, or `zipfile`. If `7z` is missing or exits non-zero, abort immediately and report the error.
- **GitHub API rate limits**: Unauthenticated requests to `api.github.com` are limited to 60 per hour per IP. If `GITHUB_TOKEN` or `GH_TOKEN` is set in the environment, pass `-H "Authorization: Bearer $GITHUB_TOKEN"` to `curl`.
- **Non-archive assets**: Only extract `.zip`, `.7z`, `.rar`, and `.tar.gz` files. Leave `.tar.xz`, `.tar.zst`, `.exe`, `.deb`, `.AppImage`, or raw binaries unextracted inside `~/=read/2.release/[<category>/]<N>.<owner>.<repo>.<asset>/`.
