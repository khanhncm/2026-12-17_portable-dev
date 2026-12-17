---
name: py-dev
description: Python (.py, uv) coding style, convention, folder structure.
---
# py-dev
always use uv python . ban bare `python` `pip`

### 1. Target and Files

- Target Windows 11 on `x86_64`.
- Use forward slashes (`/`) for all file paths.
- Prefer relative paths; use absolute paths only as a last resort.
- End all text and `.py` files with LF (`\n`), never CRLF (pass `newline="\n"` when writing files).
- Prefix newly created standalone `.py` scripts (run directly via `uv run 1.scrape.py`) and non-package folders chronologically with an incrementing integer and a dot (`1.`, `2.`, `3.`, ...) in creation order, resetting to `1.` inside each folder.
- Leave imported `.py` modules, package folders, `main.py`, and `__init__.py` unprefixed so standard `import` syntax works without `importlib` workarounds.
- Never renumber existing scripts or folders when refactoring or deleting, preserving the chronological timeline.

### 2. Control Flow and Error Handling

- Keep flow compact and flat using guard clauses, the bouncer pattern, early `return`, and short-circuiting (`and`, `or`).
- Fail fast and crash the app immediately on invalid state or bad input. Use `assert` and immediate exceptions (`ValueError`, `RuntimeError`, `FileNotFoundError`) instead of silent fallbacks (`.get(..., default)`, `or` hiding bad input) or defensive `try/except` recovery.
- Log every major execution step (e.g., `print("step: ...", flush=True)`) so the last completed step before a crash is immediately clear.

### 3. Formatting and Style

- Omit all code comments, docstrings, and notes (`#`, `"""..."""`, `'''...'''`). Let clear naming speak for itself.
- Ignore PEP 8, Black, Ruff, and Flake8 spacing and blank-line conventions.
- Keep block headers (`def`, `class`, `if`, `else:`, `for`, `while`, `with`) compact with 2-space indentation.
- Use zero blank lines anywhere in the file. Every line of code sits directly against the next, relying on syntax highlighting for readability.
- Keep lines to 100 characters max (counting leading spaces). Treat this as a soft limit only for long URLs, raw string literals, or deeply nested imports.

### 4. Hex Colors

- Always write hex color codes in lowercase (e.g., `"#1e90ff"`).
- In `.py` code, write only the lowercase hex string without swatches or comments.
- In chat messages, place a matching color swatch before the lowercase hex code (e.g., 🟦 `#1e90ff`).

## Example

```python
from pathlib import Path
def load_theme(path: str) -> str:
  assert path, "path is required"
  print("step: validate theme path", flush=True)
  target = Path(path)
  if not target.exists():
    raise FileNotFoundError(f"missing theme file: {path}")
  print("step: read theme file", flush=True)
  raw = target.read_text(encoding="utf-8")
  trimmed = raw.strip()
  if not trimmed:
    raise ValueError(f"theme file is empty: {path}")
  else:
    print("step: theme loaded", flush=True)
    return trimmed
def main() -> None:
  print("step: init app", flush=True)
  accent = "#1e90ff"
  theme = load_theme("assets/theme.txt")
  print(f"step: apply theme {theme} with {accent}", flush=True)
if __name__ == "__main__":
  main()
```

## Gotchas

- Do not leave blank lines between `import` statements, functions, classes, or blocks (override PEP 8 blank-line rules).
- Do not prefix imported `.py` modules or package folders with `1.` (Python `import` syntax rejects leading digits), and do not renumber previously created scripts or folders.
- Do not add explanatory `#` comments or `"""` docstrings, even for complex logic.
- Do not soften crashes with `try/except` fallbacks or `.get()` defaults when a failure should terminate the app.
- Do not put color swatch emojis inside `.py` source code unless they are explicitly part of user-facing string output.
