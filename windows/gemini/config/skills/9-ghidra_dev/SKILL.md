---
name: ghidra-dev
description: Ghidra analyzeHeadless and GhidraScript (.java) workflow.
---
# Ghidra Headless Workflow

Enforce dense, portable, fail-fast conventions for Ghidra `analyzeHeadless` and `GhidraScript` (`.java`) on Windows 11 x86_64. Follow `project-layout` for shared chronological numbering, renumbering, and `slop/` rules.

## Rules

1. Target Windows 11 `x86_64`. Use `/` for paths, `~/` for user home path, LF (`\n`) line endings in all `.java` and text files, and `analyzeHeadless.bat` directly from `PATH`.
1. Load `java-dev` skill for all `.java` formatting, style, and fail-fast control flow.
1. Organize every Ghidra workspace under `decompile/` (never under any `.`-prefixed path segment like `.gemini` or `.cache`):
   - `decompile/proj/` — holds `.gpr` and `.rep/` (`-import` once, then reuse with `-process <binary> -noanalysis`).
   - `decompile/<N>-<step_name>/` — chronological folder per step in `lowercase_snake_case` (`1-decompile_char_select/`, `2-inspect_char_select_args/`), never renumbering existing folders, scripts, logs, or dumps.
   - `decompile/<N>-<step_name>/<StepName>.java` — `public class <StepName> extends GhidraScript` matching the filename verbatim, with unique `<StepName>` across steps.
   - `decompile/<N>-<step_name>/slop/` — all logs and dumps with chronological numeric prefixes (`1-headless.log`, `2-<dump>.txt`, ...).
   - `decompile/<Start>-<End>/` — once a batch of 10 steps is reached, move `<Start>-<step_name>/` through `<End>-<step_name>/` into `decompile/<Start>-<End>/` (e.g., `decompile/1-10/` for steps `1-`–`10-`), preserving each folder's original numbering and contents.
1. Point `-scriptPath` to the single step folder, invoke `-postScript <StepName>.java ...`, pipe empty stdin so Windows `pause` on error does not hang, and tee stdout/stderr to `slop/1-headless.log`.
1. For unanalyzed or stripped binaries with few defined strings/functions, scan `.rdata` / `.text` raw bytes directly via `MemoryBlock.getBytes(...)` instead of relying solely on `getDefinedData` or `SymbolTable`.
1. Name functions `<Prefix><PascalCaseName>_FUN_<8hex>` (e.g., `G_MainFrameTick_FUN_004662b3`) and globals `<Prefix><PascalCaseName>_DAT_<8hex>` (e.g., `G_GameState_DAT_00beeb84`, `E_D3dDevice_DAT_006455a0`):
   - `G_` — game code and state/assets (gameplay, scenes, UI/menus, save/load, config, game loaders, app entry/loop hooks like `G_WinMain`, `G_WndProc`, `G_MainFrameTick`).
   - `E_` — reusable engine code and globals (3D scene/renderer, animation/IK, archive/compression codecs, engine audio/video).
   - `T_` — unrelated/third-party code and constants (DirectX/`d3dx`, OS/DLL import thunks, MSVC CRT, leftover dev tooling, engine utility tail, shared `.rdata` constants).
1. Scan `.text` instruction references to promote dynamic `DAT_<addr>` labels via `SymbolTable.createLabel(..., SourceType.USER_DEFINED)` (or `primary.setName(...)` if non-dynamic), skipping string literals (`Data.hasStringValue()`), jump tables, and external symbols. Infer unmapped `DAT_` prefixes from referencing functions (`G_` > `E_` > `T_` for state globals; `T_` for shared `.rdata` constants unless exclusively referenced by `G_` or `E_`).
1. Run renaming scripts without `-readOnly` so changes save to `decompile/proj/`, write `<N>-renamed_functions.txt` and `<N>-renamed_globals.txt` to `slop/`, and verify with a `-readOnly` check that no bare `FUN_<hex>` or `DAT_<hex>` remain. Pass `-readOnly` for read/dump/verification scripts.
1. Iteratively refine provisional `G_`/`E_`/`T_` symbols as understanding grows via a dedicated chronological rename step (`decompile/<N>-rename_<topic>_symbols/`), using specific `<Prefix><Subsystem><ActionOrRole>_FUN_<8hex>` / `<Prefix><Subsystem><Role>_DAT_<8hex>` names. Always preserve the `_FUN_<8hex>` / `_DAT_<8hex>` suffix, fail fast if a target address is missing, and log `<addr> <prevName> -> <newName>` to `slop/`.

## Example

```java
import ghidra.app.script.GhidraScript;
import ghidra.program.model.mem.MemoryBlock;
import java.io.FileWriter;
import java.io.PrintWriter;
public class CheckBlocks extends GhidraScript {
  @Override
  public void run() throws Exception {
    println("step: validate args and blocks");
    if (currentProgram == null) {
      throw new IllegalStateException("currentProgram is null");
    }
    String[] args = getScriptArgs();
    if (args.length < 1) {
      throw new IllegalStateException("missing output path");
    }
    MemoryBlock text = currentProgram.getMemory().getBlock(".text");
    MemoryBlock rdata = currentProgram.getMemory().getBlock(".rdata");
    if (text == null || rdata == null) {
      throw new IllegalStateException("missing .text or .rdata block");
    }
    println("step: write block ranges to " + args[0]);
    try (PrintWriter out = new PrintWriter(new FileWriter(args[0]))) {
      out.println(".text=" + text.getStart() + "-" + text.getEnd());
      out.println(".rdata=" + rdata.getStart() + "-" + rdata.getEnd());
    }
  }
}
```

```pwsh
New-Item -ItemType Directory -Force "decompile/1-check_blocks/slop" | Out-Null
"" | analyzeHeadless.bat `
  "decompile/proj" "app_audit" -process "app.EXE" -noanalysis -readOnly `
  -scriptPath "decompile/1-check_blocks" `
  -postScript "CheckBlocks.java" "decompile/1-check_blocks/slop/2-blocks.txt" `
  *>&1 | Tee-Object -FilePath "decompile/1-check_blocks/slop/1-headless.log"
```

# Gotcha
- Ghidra's `ProjectLocator` rejects any path containing a `.`-prefixed segment (e.g., `.gemini`, `.cache`).
- Ghidra's `JavaScriptProvider` requires `public class` to match `<StepName>.java` verbatim; never start a `.java` filename with a bare digit (`1-Foo.java`) or `#`.
- Dynamic `DAT_<address>` labels are missed by `SymbolTable.getAllSymbols()` alone unless instruction `Reference` targets are scanned.
- Omit `-readOnly` when renaming so changes persist to `decompile/proj/`; pass `-readOnly` for read/dump/verify steps.
