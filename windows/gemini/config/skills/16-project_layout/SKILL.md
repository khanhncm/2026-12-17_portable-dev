---
name: project-layout
description: Shared language-agnostic project folder structure, chronological numeric file/folder naming, exported asset naming, renumbering policy, out/ output isolation, and recon/ discovery probe layout
---
# Project Layout

Standardize language-agnostic folder structure, chronological numbering, exported asset naming, output isolation, and discovery probe layout across all programming languages on Windows 11 `x86_64`.

## Rules

### 1. Target, Paths, and Line Endings

- Target Windows 11 `x86_64`.
- Use forward slashes (`/`) for all paths and `~/` for the user home path.
- Prefer relative paths; use absolute paths only as a last resort.
- End all text and source files with LF (`\n`), never CRLF.

### 2. Separator Grammar & Chronological Numbering

- Use `-` (dash) strictly as the **segment separator** between structural parts (`<order>-<name>` or `<order>-<id>-<title>`).
- Use `_` (underscore) as the **internal word separator** within any single segment (no spaces, no hyphens inside words).
- Derive all date and datetime names in the `America/New_York` timezone (`EST`/`EDT`), never UTC or local machine time; format dates as `YYYY_MM_DD` and 24-hour datetimes as `YYYY_MM_DD-HH_MM_SS` using exact live seconds (never rounded to `00`, e.g., `2026_12_29` or `2026_12_29-23_55_13`), keeping `_` inside each field and `-` between date and time.
- Prefix newly created standalone scripts, outputs, and non-package/stage folders chronologically with a non-padded incrementing integer and a dash (`1-`, `2-`, `3-`, ...; sub-items `1.1-`, `1.2-`, ...) in creation order so the file explorer acts as a timeline.
- Pick the numbering basis by the folder's purpose, using these exact terms:
  - **creation order** ("chronological"): the time each item was made; the default for new scripts, outputs, and stage folders.
  - **load order**: the order the app reads/uses items at startup (e.g., `1-path.ron`, `2-graphic.ron`, `3-style.ron`).
  - **dependency order**: each item depends only on lower-numbered items.
  - **pipeline order**: sequential stages where each step's output feeds the next (e.g., `1-extract`, `2-convert`, `3-export`).
- Treat "chronological" strictly as creation order; never use it to mean load, dependency, or pipeline order.
- When the user gives a bare base name (e.g., `loud.txt`, `export.py`), automatically prepend the next chronological numeric prefix (`2-loud.txt`, `1-export.py`) unless the user explicitly asks for an unprefixed name.
- Name actively authored scripts, stage folders, manifests, summaries, and recon probes in `lowercase_snake_case` (e.g., `9-export_music/`, `1-export_music.py`, `1.1-run.ps1`, `out/1-manifest.tsv`).
- Reset numbering to `1-` inside each folder (e.g., `1-config.ps1`, `2-stage/1-run.ps1`, `out/1-result.tsv`).
- Leave standard reserved folders (`out/`, `out/smoke/`, `recon/`, `recon/out/`, `slop/`) and language-required entrypoints or package folders unprefixed (follow the active language skill for language-specific exceptions).
- Never silently renumber existing files or folders on your own; the user decides when to renumber and will ask you for a renumbering plan to discuss first.

### 3. Stage Output Isolation (`out/`)

- Write all script outputs, logs, and dumps into an unprefixed `out/` folder with chronological numeric prefixes (`out/1-<output>.*`, `out/2-<summary>.md`, ...), resetting to `1-` inside `out/`.
- Auto-create `out/` before writing and place atomic `.tmp` files inside `out/`.
- Redirect `--smoke` / `-Smoke` runs to `out/smoke/` so smoke tests never pollute real outputs in `out/`.

### 4. Discovery and Recon Probes (`recon/`)

- For format, schema, header, or data discovery before writing a main script, put reproducible read-only probes in an unprefixed `recon/` subfolder inside the relevant stage folder instead of throwaway one-liners.
- Reset numbering inside `recon/` (`recon/1-probe_<topic>.<ext>`, `recon/2-probe_<topic>.<ext>`, ...). Pair with a runner (`recon/<N>.1-run.ps1`) when the active language uses paired PowerShell runners.
- Isolate all probe dumps inside `recon/out/` (`recon/out/1-<dump>.json`, ...) rather than writing into the parent `out/`.

### 5. Exported Asset Naming (`out/<category>/`)

- Pattern: `<order>-<original_id>-<original_title>.<ext>`.
- Split bulk exports into functional category subfolders inside `out/` (e.g., `out/battle/`, `out/event_story/`), keeping numbered manifests and summaries at the `out/` root (`out/1-manifest.tsv`, `out/2-export_summary.md`).
- Preserve the **original casing** of `<id>` and `<title>`; strip apostrophes (`'`) and normalize internal spaces and non-alphanumeric runs to `_`.
- Use a non-padded chronological prefix (`<N>` for single items, `<N>.<M>` for grouped sub-items) when a verified order or ID exists in source tables/metadata.
- If **any** field (`<order>`, `<original_id>`, or `<original_title>`) is missing or undefined, set that field to `o_o` (the NULL/undefined symbol) — never omit the segment, never leave a trailing `-`, and never invent synthetic fallback numbers like `99-`.

## Layout Example

```text
9-export_music/
├── 1-export_music.py
├── 1.1-run.ps1
├── out/
│   ├── 1-manifest.tsv
│   ├── 2-export_summary.md
│   ├── battle/
│   │   ├── 2-MUSIC_ODYSSEY_BATTLE-o_o.ogg
│   │   ├── 8.1-MUSIC_COUNTERSIDE_BATTLE_HILDE_01-o_o.ogg
│   │   ├── o_o-MUSIC_BATTLE_BOSS_01-Orbital_Of_Void.ogg
│   │   └── o_o-MUSIC_BATTLE_WENDIGO-o_o.ogg
│   ├── event_story/
│   │   ├── 1-MUSIC_CASINO_01-Rabbits_Welcome_Party.ogg
│   │   ├── 8.4-MUSIC_ROSARIA_INTRO-Magical_Slayer.ogg
│   │   └── o_o-MUSIC_ROYAL_01-Danse_Libre.ogg
│   └── smoke/
└── recon/
    ├── 1-probe_fsb5_ogg.py
    ├── 1.1-run.ps1
    └── out/
        └── 1-probe_fsb5_ogg.json
```

## Gotchas

- Never leave non-trivial format or schema discovery only in shell history; capture it in `recon/<N>-probe_<topic>.<ext>` so it stays re-runnable and auditable.
- Never write probe dumps into the parent stage's `out/` folder; keep them in `recon/out/`.
- Never silently renumber existing files or folders when refactoring or deleting; wait for the user to ask for a renumbering plan.
- Do not number config/data files by creation order when they have a natural load order or dependency order; ask which basis applies if unclear.
- Never invent synthetic fallback prefixes (such as `99-`) or omit missing fields in exported asset names; always fill any missing field (`<order>`, `<original_id>`, or `<original_title>`) with `o_o`.
