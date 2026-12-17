---
name: ghidra-dev
description: Ghidra analyzeHeadless and GhidraScript (.java) workflow.
---
# ghidra-dev

Enforce a compact, fail-fast workflow for Ghidra `analyzeHeadless` and `GhidraScript` (`.java`) development on Windows 11 `x86_64`.

## When to Use

- Running `analyzeHeadless` / `analyzeHeadless.bat` against a binary or `.gpr` project.
- Writing, editing, or refactoring Ghidra `.java` scripts (`extends GhidraScript`).
- Reverse engineering binaries with headless Ghidra scripts.
- Renaming functions (`FUN_*`) and globals (`DAT_*`) in a Ghidra `.gpr` project, and iteratively refining previously renamed `G_`/`E_`/`T_` `_FUN_`/`_DAT_` symbols as their roles become clearer.

## Rules

### 1. Folder Layout and Headless Execution

- Target Windows 11 on `x86_64`.
- Use `analyzeHeadless.bat`
- Use forward slashes (`/`) for paths in code and scripts.
- Never place the Ghidra project under any path containing a `.`-prefixed segment (e.g., `.gemini`, `.cache`), as Ghidra's `ProjectLocator` rejects them.
- Organize every Ghidra workspace under `decompile/`:
  - `decompile/proj/` — holds the `.gpr` project and `.rep/` directory (`-import` once, then reuse with `-process <binary> -noanalysis`).
  - `decompile/<N>.<StepName>/` — one chronological folder per step (`1.DecompileCharSelect/`, `2.InspectCharSelectArgs/`, ...).
- Point `-scriptPath` directly to the step folder (`decompile/<N>.<StepName>`) and invoke `-postScript <StepName>.java ...`.
- Pipe empty stdin (`"" | & ".../analyzeHeadless.bat" ...`) so Windows `pause` on error does not hang, and capture stdout/stderr to a chronological log inside `slop/` in the same step folder (e.g., `decompile/<N>.<StepName>/slop/1.headless.log`).
- If the program has few defined strings/functions (unanalyzed or stripped UE/C++ binary), scan `.rdata` / `.text` raw bytes directly via `MemoryBlock.getBytes(...)` rather than relying solely on `getDefinedData` or `SymbolTable`.

### 2. Chronological Step, Script, Log, and Dump Naming

- Name step folders chronologically with a bare numeric prefix and PascalCase step name: `1.DecompileCharSelect/`, `2.InspectCharSelectArgs/`, `3.InspectCamAndInit/`.
- Name the script inside `<N>.<StepName>/` after `<StepName>.java`, matching the `public class` name verbatim (e.g., `1.DecompileCharSelect/DecompileCharSelect.java` declares `public class DecompileCharSelect extends GhidraScript`).
- Write every log and dump produced by a step inside `slop/` in its own `<N>.<StepName>/` folder (`decompile/<N>.<StepName>/slop/`) using chronological numeric prefixes: `1.headless.log`, `2.<dump>.txt`, `3.<dump>.txt`, etc.
- Never renumber existing step folders, scripts, logs, or dumps when refactoring or deleting, preserving the chronological timeline.
- End all `.java` files with LF (`\n`), never CRLF.

### 3. Java Style and Control Flow (Aligned with `java-dev`)
load java-dev skill

### 4. Symbol Naming (`G_` / `E_` / `T_` + `_FUN_<address>` / `_DAT_<address>`)

- Name functions as `<Prefix><PascalCaseName>_FUN_<8hex>` (e.g., `G_MainFrameTick_FUN_004662b3`).
- Name globals as `<Prefix><PascalCaseName>_DAT_<8hex>` (e.g., `G_GameState_DAT_00beeb84`, `E_D3dDevice_DAT_006455a0`).
- Use the following prefixes:
  - `G_` — Actual game code and game state/assets (gameplay, scenes, UI/menus, save/load, game config, game-specific loaders, plus app entry/loop hooks such as `G_WinMain`, `G_WndProc`, `G_MainFrameTick`).
  - `E_` — Reusable game engine code and engine globals (3D scene/renderer, animation/IK, archive/compression codecs, engine audio/video helpers).
  - `T_` — Everything unrelated to the game: DirectX/third-party static libs (`d3dx`), OS/DLL import thunks, MSVC CRT (`T_CrtEntry`, runtime helpers), leftover/dev tooling (e.g., `.x` exporters), engine utility tail, and shared `.rdata` constants.
- Scan `.text` instruction references to promote dynamic `DAT_<addr>` labels via `SymbolTable.createLabel(..., SourceType.USER_DEFINED)` (or `primary.setName(...)` if non-dynamic), skipping string literals (`Data.hasStringValue()`), jump tables, and external symbols.
- Infer unmapped `DAT_` prefixes from referencing functions (`G_` > `E_` > `T_` for state globals; `T_` for shared `.rdata` constants unless exclusively referenced by `G_` or `E_`).
- Run renaming scripts without `-readOnly` so changes save to `decompile/proj/`, write `<N>.renamed_functions.txt` and `<N>.renamed_globals.txt` to `slop/`, and verify with a `-readOnly` decompile/regex check that no bare `FUN_<hex>` or `DAT_<hex>` symbols remain.
- **Iteratively refine symbols as understanding grows:** Treat initial `G_`/`E_`/`T_` names as provisional. Whenever a later audit or decompile clarifies the concrete role of a `_FUN_<8hex>` or `_DAT_<8hex>` symbol (or shows a misclassified `G_`/`E_`/`T_` prefix), follow up with a dedicated chronological rename step (e.g., `decompile/<N>.Rename<Topic>Symbols/`) using specific `<Prefix><Subsystem><ActionOrRole>_FUN_<8hex>` / `<Prefix><Subsystem><Role>_DAT_<8hex>` names so future decompiles immediately reveal each symbol's role. Always preserve the `_FUN_<8hex>` / `_DAT_<8hex>` suffix so older logs and docs remain searchable, fail fast if a target address is missing, and log `<addr> <prevName> -> <newName>` to `slop/`.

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

Example PowerShell invocation from `decompile/`:

```powershell
New-Item -ItemType Directory -Force "decompile/1.CheckBlocks/slop" | Out-Null
"" | & "I:/setting/z/9.ghidra/slop/install/latest/support/analyzeHeadless.bat" `
  "decompile/proj" "app_audit" -process "app.EXE" -noanalysis -readOnly `
  -scriptPath "decompile/1.CheckBlocks" `
  -postScript "CheckBlocks.java" "decompile/1.CheckBlocks/slop/2.blocks.txt" `
  *>&1 | Tee-Object -FilePath "decompile/1.CheckBlocks/slop/1.headless.log"
```

## Gotchas

- Ghidra's `JavaScriptProvider` requires the `public class` name to match the `.java` filename verbatim; keep `<StepName>.java` inside `<N>.<StepName>/` and never start a `.java` filename with a bare digit (`1.Foo.java`) or `#`.
- Pass only the single step directory (`decompile/<N>.<StepName>`) to `-scriptPath` and keep `<StepName>` unique across steps so `-postScript` resolves unambiguously.
- Do not leave blank lines or `//` comments anywhere in the script.
- Do not swallow exceptions or silently return on missing blocks/data.
- Ghidra `DAT_<address>` labels are dynamic until promoted, so iterating `SymbolTable.getAllSymbols()` alone misses them unless instruction `Reference` targets are scanned.
- Omit `-readOnly` when running symbol-renaming scripts so changes persist to `decompile/proj/`; pass `-readOnly` for read/dump/verification scripts.
