---
name: create-github-repo
description: Create a private GitHub repo named YYYY-MM-DD_repo-name with note.md.
---
# Create GitHub Repo

Create a GitHub repository using the user's date-prefixed naming convention and initial `note.md` file.

## When to Use

  - The user asks to create a new GitHub repository (e.g., "create github repo my-app").
  - The user wants to initialize or scaffold a remote repository with the date-prefixed naming format.

## Inputs

  - `repo-name` (required): Base slug for the repository (e.g., `my-project`).
  - `visibility` (optional): Defaults to `private`. Override to `public` only if explicitly requested.
  - `description` (optional): Short repository description if provided.

## Steps

1.  Compute the current date in the `America/New_York` timezone (`EST`/`EDT`) in `YYYY-MM-DD` format. Do not rely on the local system timezone so DST transitions are handled accurately.
2.  Construct the full repository name as `<YYYY-MM-DD>_<repo-name>` (for example, `2026-12-16_my-project`).
3.  Create the GitHub repository using the GitHub CLI (`gh repo create <YYYY-MM-DD>_<repo-name> --private`, or `--public` if explicitly requested, plus `--description` if provided).
4.  Create `note.md` with the exact content: `# <repo-name>` (Use the base `repo-name` without the date prefix.)
5.  Initialize git if needed, commit `note.md`, and push to the `dev` branch.
6.  Confirm completion with the final repository name, visibility, and URL.

## Gotchas

  - Fail fast if `gh` is not authenticated or if a repository with the target name already exists.
  - Do not overwrite an existing repository or add extra boilerplate files (`README.md`, `.gitignore`, etc.) unless asked.
  - Always derive the date prefix from `America/New_York` rather than UTC or local machine time.