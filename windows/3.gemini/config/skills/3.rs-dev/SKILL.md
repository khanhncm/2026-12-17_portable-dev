---
name: rs-dev
description: Rust (.rs) coding style, convention, folder structure.
---
# rs-dev

Enforce a compact, fail-fast Rust (`.rs`) coding style targeting Windows 11 `x86_64` with dense formatting, chronological numeric file/folder naming, step logging, lowercase hex color conventions, and clippy-only verification.

## When to Use

- Writing new Rust (`.rs`) files or snippets.
- Editing, refactoring, or debugging existing Rust code.
- Organizing Rust module files and folders.
- Discussing hex colors alongside Rust development.

## Rules

### 1. Target and Files

- Target Windows 11 on `x86_64`
- Use forward slashes (`/`) for all file paths.
- Prefer relative paths; use absolute paths only as a last resort.
- End all text and `.rs` files with LF (`\n`), never CRLF.
- Prefix newly created `.rs` files and module folders chronologically with an incrementing integer and a dot (`1.`, `2.`, `3.`, ...) in creation order so the file explorer acts as a timeline of the codebase.
- Reset numbering to `1.` inside each folder (e.g., `src/1.config.rs`, `src/2.engine/1.render.rs`).
- Leave crate entrypoints (`src/main.rs`, `src/lib.rs`) and folder entrypoints (`mod.rs`, e.g., `2.engine/mod.rs`) unprefixed.
- Wire every numbered module using `#[path = "..."]` with forward slashes (e.g., `#[path = "1.config.rs"] mod config;` or `#[path = "2.engine/mod.rs"] mod engine;`).
- Never renumber existing files or folders when refactoring or deleting, preserving the chronological timeline.

### 2. Control Flow and Error Handling

- Keep flow compact and flat using guard clauses, the bouncer pattern, `let ... else`, early `return`, and short-circuiting (`&&`, `||`).
- Fail fast and crash the app immediately on invalid state or bad input. Use `.expect(...)`, `.unwrap()`, `assert!()`, and `panic!()` instead of silent fallbacks or defensive recovery.
- Log every major execution step (e.g., `println!` or `log::info!`) so the last completed step before a crash is immediately clear.

### 3. Formatting and Style

- Omit all code comments, doc comments, and notes (`//`, `/* */`, `///`, `//!`). Let clear naming speak for itself.
- Ignore `rustfmt` conventions.
- Use 1TBS (One True Brace Style): place opening `{` and `} else {` on the same line.
- Indent using 2 spaces.
- Use zero blank lines anywhere in the file. Every line of code sits directly against the next, relying on syntax highlighting for readability.
- Keep lines to 100 characters max (counting leading spaces). Treat this as a soft limit only for long URLs, raw string literals, or deeply nested imports.

### 4. Hex Colors

- Always write hex color codes in lowercase (e.g., `"#1e90ff"`).
- In `.rs` code, write only the lowercase hex string without swatches or comments.
- In chat messages, place a matching color swatch before the lowercase hex code (e.g., 🟦 `#1e90ff`).

### 5. Build and Verification

- Run `cargo clippy --bins` when verifying or linting Rust code. Never run `cargo check`
- Never run `cargo build` or `cargo run`; the user handles building and running the binary.

## Example

```rust
#[path = "1.theme.rs"]
mod theme;
#[path = "2.engine/mod.rs"]
mod engine;
fn main() {
  println!("step: init app");
  let accent = "#1e90ff";
  let loaded = theme::load_theme("assets/theme.txt");
  println!("step: apply theme {loaded} with {accent}");
  engine::run();
}
```

## Gotchas

- Do not leave blank lines between `use` statements, `#[path = "..."]` declarations, functions, or blocks.
- Do not omit `#[path = "..."]` when declaring numbered `.rs` modules or module folders.
- Do not renumber previously created files or folders when refactoring or removing items.
- Do not add explanatory `//` comments or `///` docstrings, even for complex logic.
- Do not soften crashes with `unwrap_or_default()` or `if let Ok(...)` when a failure should terminate the app.
- Do not put color swatch emojis inside `.rs` source code unless they are explicitly part of user-facing string output.
- Do not run `cargo build` or `cargo run`—stick strictly to `cargo clippy --bins` and leave building/running to the user.
