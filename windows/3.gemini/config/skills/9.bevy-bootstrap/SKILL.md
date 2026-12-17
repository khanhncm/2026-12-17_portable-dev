---
name: bevy-bootstrap
description: Bootstrap a Bevy 0.20 Rust project from template (rs-dev conventions).
---
# bevy-bootstrap

Scaffold a new Windows 11 `x86_64` Bevy `0.20` Rust project from the bundled `template/` directory following `rs-dev` conventions.

## When to Use

- Creating or bootstrapping a new Bevy `0.20` Rust project.
- Initializing a clean game skeleton with state machine, logging, and dev run script.

## Included Template (`template/`)

- `Cargo.toml`: Edition `2024`, `bevy` `0.20` (`3d`, `ui`, `audio`), `bevy_rapier3d` `0.37`, `image` `0.25` (`bmp`, `tga`, `png`), `ron`, `serde`, `serde_json`, `tracing`, `tracing-appender`, `tracing-subscriber`, and `opt-level = 3` dev/release profiles.
- `1.build.run.dev.ps1`: Fail-fast PowerShell script to run `cargo run`.
- `src/main.rs`: Configures `DefaultPlugins` with custom `LogPlugin` layers and a `1280x720` `WindowPlugin`, initializes `GameState`, and registers `GamePlugin`.
- `src/1.state.rs`: Defines `GameState` (`Boot`, `Main`, `Exit`).
- `src/2.engine/mod.rs` & `src/2.engine/1.logger.rs`: New York timezone `tracing` formatter for console + non-blocking daily file writer to `data/log/YYYY-MM-DD.log`.
- `src/3.game/mod.rs`, `src/3.game/1.boot.rs`, `src/3.game/2.main.rs`: `GamePlugin` wiring `Boot` -> `Main` (3D camera, directional light, `Escape` to exit) -> `Exit`.

## Steps

1. Copy all files from `template/` (located alongside this `SKILL.md`) into the target project directory, preserving the folder structure and LF (`\n`) line endings.
2. Update `package.name` in `Cargo.toml` and `Window.title` in `src/main.rs` if the user specified a project or window name.
3. Follow `rs-dev` conventions for any further edits (zero comments, zero blank lines, 2-space 1TBS, chronological numeric prefixes with `#[path = "..."]`, unprefixed `main.rs`/`mod.rs`, fail-fast).
4. Verify with `cargo clippy --bins` (never run `cargo build` or `cargo run`).
