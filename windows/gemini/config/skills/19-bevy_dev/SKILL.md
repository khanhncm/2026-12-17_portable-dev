---
name: bevy-dev
description: Bevy UI, DPI scaling, layout, and rendering conventions and gotchas.
---
# bevy-dev

## Reference Guide

- Before writing, migrating, debugging, planning, auditing, reviewing, or analyzing anything Bevy-related, check the relevant topic skill(s) in `~/=read/3.guide/1.chrisgliddon.bevy-skills/skills/` **first** (before or alongside raw Bevy source in `~/=read/1.dep/rust/1.bevyengine.bevy`), starting with `bevy/SKILL.md` or the matching topic skill (`bevy-ui`, `bevy-ecs-systems`, `bevy-audio`, `bevy-assets`, `bevy-save-load`, `bevy-diagnostics-profiling`, `bevy-rendering`, `bevy-migration-0-19-to-0-20`, etc.).
- Always look for an out-of-the-box Bevy solution (built-in components, widgets, tools, systems, or functions) in the guide or Bevy crate before deciding to write a custom implementation.

## Rules

### 1. DPI Scaling: Physical vs Logical Pixels

- `ComputedNode::size()` and `ComputedNode::content_size()` are in **physical pixels**.
- `Val::Px`, `ScrollPosition`, `UiGlobalTransform` layout offsets, and pointer logical positions are in **logical pixels**.
- Always multiply `ComputedNode` sizes by `computed.inverse_scale_factor()` before mixing them with `ScrollPosition`, `Val::Px`, or logical pointer coordinates:
  ```rust
  let inv = computed.inverse_scale_factor();
  let content_h = computed.content_size().y * inv;
  let view_h = computed.size().y * inv;
  let max_y = (content_h - view_h).max(0.0);
  ```
- When converting pointer logical coordinates to physical UI space, multiply by `target.scale_factor() / ui_scale.0`.

### 2. Flexbox and Overflow Clamping (Taffy)

- `OverflowAxis::Clip` only clips visuals after layout and does **not** clamp a flex container's minimum width for `no_wrap()` text.
- Use `OverflowAxis::Hidden` (or `OverflowAxis::Scroll`) on the constrained axis (and `min_width: Val::Px(0.0)` where needed) to prevent children from expanding flex parents.
- `Overflow::scroll_y()` sets `x: Visible, y: Scroll`, leaving the X axis unclamped; set `Overflow { x: OverflowAxis::Hidden, y: OverflowAxis::Scroll }` when horizontal clamping is required.

## Gotchas

- Never feed `computed.size()` or `computed.content_size()` directly into `ScrollPosition.y` or `max_y` without multiplying by `computed.inverse_scale_factor()`; on 125%/150% Windows DPI scaling this overshoots downward by the scale factor.
- Never assume `Overflow::clip()` or `Overflow::scroll_y()` clamps flex item widths.
- `TextReadWriteMode::ReadOnly` uses `TextCursorStyle::unfocused_selection_color` (not `selection_color`) in Bevy 0.20 (`bevy_ui_render/src/text.rs`); set `unfocused_selection_color` to your selection color or read-only selections will be invisible.
- `WinitSettings` `UpdateMode::reactive_low_power` still wakes on cursor movement over an unfocused window; with VSync off, pair it with a sleep-only unfocused FPS cap so hovering doesn't spike FPS.
- `bevy_ui_widgets` (`Button`, `Slider`, `TextInput`) hardcode `PointerButton::Primary` in Bevy 0.20; use custom pointer observers when configurable mouse buttons are required.
- `bevy_winit` resets `ButtonInput<KeyCode>` on window unfocus, but does **not** reset `ButtonInput<MouseButton>` or custom drag states.
- During Windows minimize/restore, `ComputedNode` sizes can transiently shrink to tiny values (or `0.0`); never call `val.clamp(min_px, node_size)` without bounding `min_px` with `min_px.min(node_size)` (otherwise `f32::clamp` panics with `min > max`).
- Never put `Pickable { should_block_lower: false, is_hoverable: true }` on a `TextInput` or on an overlay above a `TextInput`; firing `PointerPress` on two overlapping entities breaks `press.count` for double/triple-click selection. Keep `TextInput` blocking with `Hovered::default()` and walk `ChildOf` for parent hover detection instead.
