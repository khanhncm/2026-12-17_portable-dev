---
name: js-dev
description: JavaScript (.js, .mjs, .cjs) coding style, convention, folder structure.
---
# js-dev

Enforce a compact, fail-fast JavaScript (`.js`, `.mjs`, `.cjs`) coding style targeting Windows 11 `x86_64` with dense formatting, chronological numeric file/folder naming, step logging, and lowercase hex color conventions.

## When to Use

- Writing new JavaScript (`.js`, `.mjs`, `.cjs`) files or snippets.
- Editing, refactoring, or debugging existing JavaScript code.
- Organizing JavaScript module files and folders.
- Discussing hex colors alongside JavaScript development.

## Rules

### 1. Target and Files

- Target Windows 11 on `x86_64`.
- Use forward slashes (`/`) for all file paths.
- Prefer relative paths; use absolute paths only as a last resort.
- End all text and JavaScript files with LF (`\n`), never CRLF.
- Prefix newly created `.js`, `.mjs`, and `.cjs` files and module folders chronologically with an incrementing integer and a dot (`1.`, `2.`, `3.`, ...) in creation order so the file explorer acts as a timeline of the codebase.
- Reset numbering to `1.` inside each folder (e.g., `src/1.config.js`, `src/2.engine/1.render.js`).
- Leave root entrypoints (`main.js`, `index.js`) and folder entrypoints (`index.js`, e.g., `2.engine/index.js`) unprefixed.
- Import numbered files using relative forward-slash paths (e.g., `import { loadTheme } from "./1.theme.js";`).
- Never renumber existing files or folders when refactoring or deleting, preserving the chronological timeline.

### 2. Control Flow and Error Handling

- Keep flow compact and flat using guard clauses, the bouncer pattern, early `return`, and short-circuiting (`&&`, `||`).
- Fail fast and crash the app immediately on invalid state or bad input. Throw `new Error(...)` immediately on invalid conditions instead of silent fallbacks (`??`, `||` hiding bad input) or defensive `try/catch` recovery.
- Log every major execution step (e.g., `console.log("step: ...")`) so the last completed step before a crash is immediately clear.

### 3. Formatting and Style

- Omit all code comments, JSDoc comments, and notes (`//`, `/* */`, `/** */`). Let clear naming speak for itself.
- Ignore Prettier, ESLint, and StandardJS spacing and blank-line conventions.
- Use 1TBS (One True Brace Style): place opening `{` and `} else {` on the same line.
- Indent using 2 spaces.
- Use zero blank lines anywhere in the file. Every line of code sits directly against the next, relying on syntax highlighting for readability.
- Keep lines to 100 characters max (counting leading spaces). Treat this as a soft limit only for long URLs, template literals, or deeply nested imports.

### 4. Hex Colors

- Always write hex color codes in lowercase (e.g., `"#1e90ff"`).
- In JavaScript code, write only the lowercase hex string without swatches or comments.
- In chat messages, place a matching color swatch before the lowercase hex code (e.g., 🟦 `#1e90ff`).

## Example

```javascript
import { loadTheme } from "./1.theme.js";
import { runEngine } from "./2.engine/index.js";
function main() {
  console.log("step: init app");
  const accent = "#1e90ff";
  const theme = loadTheme("assets/theme.txt");
  console.log(`step: apply theme ${theme} with ${accent}`);
  runEngine();
}
main();
```

## Gotchas

- Do not leave blank lines between `import` statements, functions, or blocks.
- Do not renumber previously created files or folders when refactoring or removing items.
- Do not add explanatory `//` comments or `/** */` JSDoc blocks, even for complex logic.
- Do not soften crashes with `try/catch` fallbacks or default coalescing when a failure should terminate the app.
- Do not put color swatch emojis inside JavaScript source code unless they are explicitly part of user-facing string output.
