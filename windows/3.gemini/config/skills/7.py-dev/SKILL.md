---
name: py-dev
description: Python (.py, uv) coding style, convention, folder structure.
---
# Python Coding Style

Enforce dense, portable, fail-fast conventions for Python (`uv`) scripts on Windows 11 x86_64.

## Rules

1. Target Windows 11 `x86_64`. Use `/` for paths, `~/` for user home path, and LF (`\n`) line endings in all text and `.py` files (pass `newline="\n"` when writing files).
1. Always use `uv` for Python (e.g., `uv run`, `uv add`); ban bare `python` and `pip`.
1. Prefix newly created standalone `.py` scripts (run directly via `uv run 1.scrape.py`) and non-package folders chronologically with an incrementing integer and a dot (`1.`, `2.`, `3.`, ...) in creation order, resetting to `1.` inside each folder. Leave imported `.py` modules, package folders, `main.py`, and `__init__.py` unprefixed, and never renumber existing files or folders.
1. Fail fast: use guard clauses, bouncer pattern, early `return`, short-circuiting (`and`, `or`), `assert`, and immediate exceptions (`ValueError`, `RuntimeError`, `FileNotFoundError`) so invalid states crash immediately. Ban silent fallbacks (`.get(..., default)`, `or` hiding bad input) and defensive `try/except` recovery.
1. Favor `continue`, `break`, `raise`, no nested `if`.
1. Handle bad case first, happy path later. Handle short path first, long path later.
1. Prefer relative paths; use absolute paths only as a last resort.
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
- Never prefix imported `.py` modules or package folders with `1.` (Python `import` syntax rejects leading digits).
- Never put color swatch emojis inside `.py` source code unless part of user-facing output.
