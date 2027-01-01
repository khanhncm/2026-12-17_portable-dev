---
name: publish-github
description: Publish an existing local folder as a standalone GitHub repository.
---
# Publish GitHub

Publish an existing local `publish/` folder as a standalone GitHub repository by composing with `create-github-repo`.

## Inputs

  - `publish/` (required): Staging/publish folder — always named `publish/`.
  - `repo_name` (required): Base slug for the repository in `lowercase_snake_case` (e.g., `audio_player`).
  - `description` (optional): Short repository description if provided.

## Steps

1.  Keep `1-sync.ps1` with sidecars `1.1-whitelist.txt` (relative paths to mirror) and `1.2-blacklist.txt` (trailing `/` for `/XD` dirs like `.git/`, `target/`, `out/`, `doc/`, and patterns for `/XF` files like `*.o.md`) as siblings **outside** `publish/` so the private internal repo tracks them and `publish/` stays clean. `1-sync.ps1` performs a **keep + clean + mirror** sync (wipes `publish/` before mirroring while preserving target-owned files such as `.git`, `README.md`, `AGENTS.md`, `1-release.ps1`, an optional publish-only root `.gitignore`, and local build/asset caches like `target/` so the user can smoke-test builds inside `publish/` before switching to `public` without wiping incremental caches or hitting `rust-analyzer` file locks) via `robocopy`, where blacklist always overrides whitelist. Never copy `*.o.md` into `publish/`.
2.  Check `publish/` has a `README.md`. Copy project `.gitignore` files via `1-sync.ps1`; only add a preserved root `publish/.gitignore` (and list `.gitignore` in `$keep`) when `publish/` needs publish-only ignore rules for paths intentionally tracked in the internal repo (e.g., local user/dev settings kept for fresh-user smoke tests in `publish/`).
3.  If `publish/` does not already have its own `.git` directory, run `git -C publish init -b dev` **before** running any other `git` or `gh` command so an outer parent repo is never modified.
4.  Use `create-github-repo` to name (`YYYY_MM_DD-<repo_name>` in `America/New_York`) and create the **private** GitHub repository (skipping its empty-repo `note.o.md` step since `publish/` is not empty). The user will explicitly ask to switch it to `public` when ready.
5.  Add `origin` pointing to the new repository, stage files with `git -C publish add .`, and inspect `git -C publish status --short` to verify no `*.o.md`, build artifacts, logs, or caches are staged.
6.  Commit and push to `dev`: `git -C publish commit -m "initial commit" && git -C publish push -u origin dev`.
7.  Confirm completion with the final repository name, `private` visibility, branch, and URL.

## Gotchas

  - Always initialize `.git` inside `publish/` first when `publish/` lives inside an outer git repository; otherwise `git checkout`, `git add`, or `gh repo create` can accidentally act on the outer repo.
  - Always create as `private`; the user will explicitly ask to switch to `public` when ready.
  - Fail fast if `gh` is not authenticated or if a repository with the target name already exists.
