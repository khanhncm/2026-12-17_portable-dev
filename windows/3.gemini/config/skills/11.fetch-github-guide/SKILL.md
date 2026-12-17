---
name: fetch-github-guide
description: Clone or update GitHub docs, guides, or agent skills into ~/3.guide/ with version.txt.
---
# Fetch GitHub Guide

Download or update GitHub documentation and AI agent skill repositories into `~/3.guide/<N>.<owner>.<repo>` via a shallow git clone (`--depth 1`) and record provenance in `version.txt`.

## When to Use

- The user asks to clone, download, or add a GitHub documentation, guide, or AI agent skill repository to `~/3.guide/`.
- The user asks to update an existing `~/3.guide/<N>.<owner>.<repo>` repository or refresh its `version.txt`.

## Steps

### 1. Determine the Target Directory

1. Parse `<owner>` and `<repo>` from the GitHub URL (strip `.git` or trailing paths) and convert both to lowercase.
2. List `~/3.guide/` (create it with `mkdir -p ~/3.guide/` if missing):
   - If a directory matching `*.<owner>.<repo>` already exists, reuse its existing `<N>` (update mode). Confirm before overwriting if the user did not ask to update.
   - Otherwise, use the index `#` explicitly specified by the user, or auto-assign `max(existing N) + 1` (starting at `1` if `~/3.guide/` is empty).
3. Set the target path to `~/3.guide/<N>.<owner>.<repo>`.

### 2. Shallow Git Clone

1. For a new guide/skill repository, run:

```bash
git clone --depth 1 https://github.com/<owner>/<repo>.git ~/3.guide/<N>.<owner>.<repo>
```

Add `--branch <tag_or_branch>` if the user specifies a branch or tag.

2. For updating an existing shallow clone, run:

```bash
git -C ~/3.guide/<N>.<owner>.<repo> fetch --depth 1 origin <branch>
git -C ~/3.guide/<N>.<owner>.<repo> reset --hard origin/<branch>
```

3. Read the full commit hash with `git -C ~/3.guide/<N>.<owner>.<repo> rev-parse HEAD`.
4. Detect the version from project manifests (`Cargo.toml`, `package.json`, `pyproject.toml`), release tags, or the commit message. If a workspace has a distinct sub-crate version (for example, engine vs. bindings), note both cleanly on the version line.

### 3. Write `version.txt`

Write `~/3.guide/<N>.<owner>.<repo>/version.txt` with exactly 4 lines:

```text
https://github.com/<owner>/<repo>
<full-40-char-commit-sha>
version <version>
Shallow-cloned from GitHub (git clone --depth 1 https://github.com/<owner>/<repo>.git).
```

### 4. Verify

Run a quick check before reporting completion:

```bash
ls -la ~/3.guide/<N>.<owner>.<repo>/
cat ~/3.guide/<N>.<owner>.<repo>/version.txt
```

Confirm the directory is populated and `version.txt` contains all 4 lines with a valid 40-character commit hash.
