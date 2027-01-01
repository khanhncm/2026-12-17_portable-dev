---
name: fetch_github_guide
description: Clone or update GitHub docs, guides, or agent skills into ~/=read/3.guide/ with version.txt and note.md index.
---
# Fetch GitHub Guide

Download or update GitHub documentation and AI agent skill repositories into `~/=read/3.guide/[<category>/]<N>.<owner>.<repo>` via a shallow git clone (`--depth 1`), record provenance in `version.txt`, and keep `~/=read/3.guide/note.md` in sync.

## When to Use

- The user asks to clone, download, or add a GitHub documentation, guide, or AI agent skill repository to `~/=read/3.guide/`.
- The user asks to update an existing `~/=read/3.guide/[<category>/]<N>.<owner>.<repo>` repository or refresh its `version.txt`.

## Steps

### 1. Determine the Target Directory

1. Parse `<owner>` and `<repo>` from the GitHub URL (strip `.git` or trailing paths) and convert both to lowercase.
2. List `~/=read/3.guide/` (or the matching category subfolder; create it with `mkdir -p` if missing):
   - If a directory matching `*.<owner>.<repo>` already exists, reuse its existing `<N>` (update mode). Confirm before overwriting if the user did not ask to update.
   - Otherwise, use the index `#` explicitly specified by the user, or auto-assign `max(existing N) + 1` (starting at `1` if the folder is empty).
3. Set the target path to `~/=read/3.guide/[<category>/]<N>.<owner>.<repo>`.

### 2. Shallow Git Clone

1. For a new guide/skill repository, run:

```bash
git clone --depth 1 https://github.com/<owner>/<repo>.git ~/=read/3.guide/[<category>/]<N>.<owner>.<repo>
```

Add `--branch <tag_or_branch>` if the user specifies a branch or tag.

2. For updating an existing shallow clone, run:

```bash
git -C ~/=read/3.guide/[<category>/]<N>.<owner>.<repo> fetch --depth 1 origin <branch>
git -C ~/=read/3.guide/[<category>/]<N>.<owner>.<repo> reset --hard origin/<branch>
```

3. Read the full commit hash with `git -C ~/=read/3.guide/[<category>/]<N>.<owner>.<repo> rev-parse HEAD`.
4. Detect the version from project manifests (`Cargo.toml`, `package.json`, `pyproject.toml`), release tags, or the commit message. If a workspace has a distinct sub-crate version (for example, engine vs. bindings), note both cleanly on the version line.

### 3. Write `version.txt`

Write `~/=read/3.guide/[<category>/]<N>.<owner>.<repo>/version.txt` with exactly 4 lines:

```text
https://github.com/<owner>/<repo>
<full-40-char-commit-sha>
version <version>
Shallow-cloned from GitHub (git clone --depth 1 https://github.com/<owner>/<repo>.git).
```

### 4. Update `note.md`

Maintain `~/=read/3.guide/note.md` as the master index of cloned guides/skills:

1. Create `~/=read/3.guide/note.md` if it does not exist.
2. Group entries under `# <category>` headings matching each subfolder name, or list top-level entries directly as `<N>. https://github.com/<owner>/<repo>` if uncategorized.
3. For a newly added guide/skill repo, append `<N>. https://github.com/<owner>/<repo>` under its `# <category>` heading (or top-level list), matching the folder's numeric prefix `<N>`.
4. On update mode, verify the entry is already present without duplicating it.

### 5. Verify

Run a quick check before reporting completion:

```bash
ls -la ~/=read/3.guide/[<category>/]<N>.<owner>.<repo>/
cat ~/=read/3.guide/[<category>/]<N>.<owner>.<repo>/version.txt
cat ~/=read/3.guide/note.md
```

Confirm the directory is populated, `version.txt` contains all 4 lines with a valid 40-character commit hash, and `note.md` lists the repo under the right heading.
