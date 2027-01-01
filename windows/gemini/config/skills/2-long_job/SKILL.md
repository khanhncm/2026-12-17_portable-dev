---
name: long_job
description: Handle long-running, batch, or timeout-prone jobs in any tool, programming language
---
# Long Job Handling

Standardize language-agnostic patterns for resumable, atomic, fail-fast batch jobs and timeout-safe execution.

## Rules

1. **Atomic `.tmp` write:** Write each output to `<dst>.tmp`, flush and close, then atomically replace `<dst>` (e.g., `File.Move(tmp, dst, true)`, `os.replace(tmp, dst)`, `std::fs::rename(tmp, dst)`, `Move-Item -Force`). Never write directly to `<dst>`.
2. **Idempotent resume:** Skip an item only when `<dst>` exists and `<dst>.tmp` does not, unless `--overwrite` is set. Treat any leftover `<dst>.tmp` as an interrupted write and reprocess it.
3. **Batch CLI flags:** Expose `--smoke` (default `false`), `--limit <N>`, `--filter <pattern>`, and `--overwrite` so any job can be smoke-tested, scoped, or force-rebuilt without editing source code. When `--smoke` is set, run a small built-in sample (e.g., 10–20 items unless `--limit` is also passed), redirect all outputs to `out/smoke/` (never touching `out/`), and auto-overwrite inside `out/smoke/` so repeated smoke runs are not skipped.
4. **Smoke-run on 60s timeout:** If a task times out at 60s, run with `--smoke` for a clean ~10s smoke run into `out/smoke/` that proves end-to-end correctness without polluting `out/`. Then give the user the exact full-run command (without `--smoke`) to generate the real output in `out/`.
5. **Step and item logging:** Log `step:` milestones and per-item status (`OK`, `SKIP`, `EMPTY`) with progress counts (`[i/N]`) so stalls and crash points are immediately obvious.
6. **Fail fast:** Crash immediately on missing inputs, bad state, or unexpected errors. Ban silent `try/catch` skips that leave invisible gaps in batch outputs.
7. **Verify before handoff:** Pair bulk generators with a fast verification pass (header, schema, or count check) before downstream use or deployment.

## Gotchas

- Always check both `exists(dst)` and `!exists(tmp)` before skipping; checking only `dst` can miss an interrupted overwrite.
- Never let `--smoke` write into `out/`; keeping smoke outputs isolated in `out/smoke/` prevents overwriting real outputs or tricking idempotent resume.
- Keep manifests consistent on resume: either preserve prior metadata for skipped items or note when `--overwrite` is required for full stats.
- Never silently truncate a batch job without telling the user it was a smoke run.
