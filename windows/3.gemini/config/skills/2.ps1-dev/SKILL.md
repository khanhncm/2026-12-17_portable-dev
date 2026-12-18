---
name: ps1-dev
description: PowerShell 7+ (pwsh) coding style, convention, folder structure.
---
# PowerShell Coding Style

Enforce dense, portable, fail-fast conventions for PowerShell 7+ scripts on Windows 11 x86_64.

## Rules

1. Target Windows 11 `x86_64`. Use `/` for paths, use `~/` for user home path, and LF (`\n`) line endings in all text files.
1. Target `pwsh` 7+ and favor modern PowerShell 7+ syntax (ban legacy PowerShell 5.1 idioms):

   ```pwsh
   $status = $ok ? 'pass' : 'fail'
   $name ??= 'default'
   $out =$val ?? 'fallback'
   dotnet build && dotnet test
   $items | ForEach-Object -Parallel { ... } -ThrottleLimit 4
   ```

1. Prefix newly created `.ps1` scripts and folders chronologically with an incrementing integer and a dot (`1.`, `2.`, `3.`, ...) in creation order, resetting to `1.` inside each folder (e.g., `1.config.ps1`, `2.tasks/1.build.ps1`). Leave root entrypoints (e.g., `main.ps1`) unprefixed, dot-source numbered scripts via `$PSScriptRoot` with forward slashes (e.g., `. "$PSScriptRoot/1.config.ps1"`), and never renumber existing files or folders.
1. Set `$ErrorActionPreference = 'Stop'` at the top (under `param`). Fail fast: use guard clauses, bouncer pattern, early return, and short-circuiting so invalid states crash immediately. 
1. favor continue, break, throw, no nested if
1. handle bad case first, happy path later . handle short path first, long path later.
1. Anchor paths for portability with `$PSScriptRoot`, `Resolve-Path`, (ban `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath`),`Push-Location`, and `Pop-Location`. Prefer relative paths; use absolute paths only as a last resort.
1. use `/` string interpolation to build path (ban `Join-Path:`) . use `-replace '\\', '/'` to normalize path
1. Assign a default value to every `.ps1` parameter in `param(...)`.
1. Omit all comments, doc blocks, and notes. Let names and structure speak for themselves.
1. Format using 1TBS (One True Brace Style) and 2-space indentation.
1. Remove all blank lines between code lines. Ignore `PSScriptAnalyzer` rules.
1. Keep lines to 100 characters max (counting spaces); relax only for long URLs, raw string literals, or deeply nested imports.
1. Write hex colors in lowercase (e.g., `🟦 #3b82f6`).
1. Log every major execution step.

# Gotcha
ban `$ProgressPreference = 'SilentlyContinue'`
