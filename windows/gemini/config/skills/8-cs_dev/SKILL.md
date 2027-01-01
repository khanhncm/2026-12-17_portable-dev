---
name: cs-dev
description: C# (.cs, dotnet) coding style, convention, folder structure.
---
# C# Coding Style

Enforce dense, portable, fail-fast conventions for C# (`.cs`, `dotnet`) code on Windows 11 x86_64. Follow `project-layout` for shared chronological numbering, exported asset naming, renumbering, `out/`, and `recon/` rules.

## Rules

1. Follow `project-layout` for Windows 11 `x86_64`, `/` paths, `~/` home, LF (`\n`) line endings, chronological numbering (`1-`, `1.1-`, `lowercase_snake_case`), `out/`, and `recon/` probes.
1. Target modern `.NET` (`dotnet` SDK, file-scoped namespaces, top-level statements for entrypoints, `dotnet build && dotnet test`, `dotnet run`).
1. Leave `Program.cs`, `.csproj`-compiled class/namespace files, and project folders unprefixed.
1. For file-based apps (`.cs` files run directly via `dotnet run 1-app.cs`), write all outputs, logs, and dumps into `slop/` with chronological numeric prefixes (`1-<output>.txt`, `2-<run>.log`, ...), resetting to `1-` inside `slop/`. Add `#:property ArtifactsPath=slop/target` at the top so `dotnet run 1-app.cs` directs compiled binaries and build artifacts into `slop/target/`.
1. Fail fast: use guard clauses, bouncer pattern, early `return`, short-circuiting (`&&`, `||`), `ArgumentNullException.ThrowIfNull`, `ArgumentException.ThrowIfNullOrWhiteSpace`, and immediate exceptions (`InvalidOperationException`, `FileNotFoundException`) so invalid states crash immediately. Ban silent fallbacks (`??` hiding bad input) and defensive `try/catch` recovery.
1. Favor `continue`, `break`, `throw`, no nested `if`.
1. Handle bad case first, happy path later. Handle short path first, long path later.
1. Use `/` string interpolation or `.Replace('\\', '/')` to normalize paths.
1. Omit all comments, XML doc blocks (`///`), and notes (`//`, `/* */`). Let names and structure speak for themselves.
1. Format using 1TBS (One True Brace Style: `{`, `} else {`, `} catch (...) {` on the same line) and 2-space indentation.
1. Remove all blank lines between code lines. Ignore `dotnet format`, `.editorconfig`, and StyleCop spacing rules.
1. Keep lines to 100 characters max (counting spaces); relax only for long URLs, raw string literals (`"""..."""`), or deeply nested `using`s.
1. Write hex colors in lowercase (e.g., `🟦 #3b82f6`; in `.cs` code, use only the lowercase hex string without swatches).
1. Log every major execution step (e.g., `Console.WriteLine("step: ...")`).

## Example

```csharp
using System;
using System.Collections.Generic;
using System.IO;
static List<string> LoadLines(string path) {
  ArgumentException.ThrowIfNullOrWhiteSpace(path);
  Console.WriteLine("step: read theme file");
  if (!File.Exists(path)) {
    throw new FileNotFoundException($"missing file: {path}");
  }
  List<string> outLines = [];
  foreach (string raw in File.ReadAllLines(path)) {
    string line = raw.Trim();
    if (string.IsNullOrEmpty(line)) {
      continue;
    }
    outLines.Add(line);
  }
  if (outLines.Count == 0) {
    throw new InvalidOperationException($"empty file: {path}");
  }
  return outLines;
}
Console.WriteLine("step: init app");
string accent = "#3b82f6";
List<string> items = LoadLines("assets/theme.txt");
Console.WriteLine($"step: loaded {items.Count} items with {accent}");
```

# Gotcha
- Never prefix `Program.cs` or `.csproj`-compiled namespace folders with `1-`.
- Never swallow exceptions in empty `catch` blocks.
- Never put color swatch emojis inside `.cs` source code unless part of user-facing output.
