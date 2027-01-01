---
name: create_github_repo
description: Create a private GitHub repo named YYYY_MM_DD-repo_name with note.o.md.
---
# Create GitHub Repo

Create a GitHub repository using the user's date-prefixed naming convention and an initial empty `note.o.md` file when empty.

## Inputs

  - `repo_name` (required): Base slug for the repository in `lowercase_snake_case` (e.g., `my_project`).
  - `description` (optional): Short repository description if provided.

## Steps

1.  Compute the current date in the `America/New_York` timezone (`EST`/`EDT`) in `YYYY_MM_DD` format. Do not rely on the local system timezone so DST transitions are handled accurately.
2.  Construct the full repository name as `<YYYY_MM_DD>-<repo_name>` (for example, `2026_12_16-my_project`).
3.  Create the private GitHub repository using the GitHub CLI (`gh repo create <YYYY_MM_DD>-<repo_name> --private`, plus `--description` if provided).
4.  If the repository/folder is empty (no files), create an empty `note.o.md`.
5.  Initialize git if needed, commit `note.o.md`, and push to the `dev` branch.
6.  Confirm completion with the final repository name, `private` visibility, and URL.

## Gotchas

  - Fail fast if `gh` is not authenticated or if a repository with the target name already exists.
  - Do not overwrite an existing repository or add extra boilerplate files (`README.md`, `.gitignore`, etc.) unless asked.
  - Always derive the date prefix from `America/New_York` rather than UTC or local machine time.
  - Always create repositories as `private`. Never create a `public` repository with this skill.
