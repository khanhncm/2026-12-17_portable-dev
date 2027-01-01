---
name: py-dev
description: Python (.py, uv) coding style, convention, folder structure.
---
# Python Coding Style

Enforce dense, portable, fail-fast conventions for Python (`uv`) scripts on Windows 11 x86_64. Follow `project-layout` for shared chronological numbering, exported asset naming, renumbering, `out/`, and `recon/` rules.

## Rules

1. Follow `project-layout` for Windows 11 `x86_64`, `/` paths, `~/` home, LF (`\n`, pass `newline="\n"` when writing files), chronological numbering (`1-`, `1.1-`, `lowercase_snake_case`), `out/`, and `recon/` probes.
1. Always use `uv` for Python; ban bare `python` and `pip`. For standalone numbered scripts, pass dependencies via `uv run --python 3.12 --with <pkg>` (pinning a wheel-ready Python version when needed) instead of creating `pyproject.toml`, `uv.lock`, `.venv`, or `# /// script` headers.
1. Leave imported `.py` modules, package folders, `main.py`, and `__init__.py` unprefixed (Python `import` syntax rejects leading digits).
1. Pair every standalone script `<N>-<name>.py` (including `recon/<N>-probe_<topic>.py`) with a `pwsh 7+` runner `<N>.1-run.ps1` (following `ps1-dev`, starting with `#Requires -Version 7.0`, anchoring paths to `$PSScriptRoot`, and forwarding script flags such as `-Overwrite`, `-Limit`, `-Filter`, `-Offline`). Run via `pwsh -NoProfile -File "./<N>.1-run.ps1"` instead of ad-hoc `uv run` commands.
1. Fail fast: use guard clauses, bouncer pattern, early `return`, short-circuiting (`and`, `or`), `assert`, and immediate exceptions (`ValueError`, `RuntimeError`, `FileNotFoundError`) so invalid states crash immediately. Ban silent fallbacks (`.get(..., default)`, `or` hiding bad input) and defensive `try/except` recovery.
1. Favor `continue`, `break`, `raise`, no nested `if`.
1. Handle bad case first, happy path later. Handle short path first, long path later.
1. Omit all comments, docstrings, and notes (`#`, `"""..."""`, `'''...'''`). Let names and structure speak for themselves.
1. Format compactly with 2-space indentation.
1. Remove all blank lines between code lines. Ignore PEP 8, Black, Ruff, and Flake8 spacing/blank-line rules.
1. Keep lines to 100 characters max (counting spaces); relax only for long URLs, raw string literals, or deeply nested imports.
1. Write hex colors in lowercase (e.g., `🟦 #3b82f6`; in `.py` code, use only the lowercase hex string without swatches).
1. Log every major execution step (e.g., `print("step: ...", flush=True)`).

## Example

```python
from pathlib import Path
def load_lines(path: str) -> list[str]:
  assert path, "path is required"
  print("step: read theme file", flush=True)
  target = Path(path)
  if not target.exists():
    raise FileNotFoundError(f"missing file: {path}")
  out: list[str] = []
  for raw in target.read_text(encoding="utf-8").splitlines():
    line = raw.strip()
    if not line:
      continue
    out.append(line)
  if not out:
    raise ValueError(f"empty file: {path}")
  return out
def main() -> None:
  print("step: init app", flush=True)
  accent = "#3b82f6"
  items = load_lines("assets/theme.txt")
  print(f"step: loaded {len(items)} items with {accent}", flush=True)
if __name__ == "__main__":
  main()
```

# Gotcha
- Never prefix imported `.py` modules or package folders with `1-` (Python `import` syntax rejects leading digits).
- Never put color swatch emojis inside `.py` source code unless part of user-facing output.
- `#Requires -Version 7.0` in `<N>.1-run.ps1` is a PowerShell parser directive, not a comment.
