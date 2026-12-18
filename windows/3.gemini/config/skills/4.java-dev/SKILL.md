---
name: java-dev
description: Java (.java) coding style, convention, folder structure.
---
# Java Coding Style

Enforce dense, portable, fail-fast conventions for Java (`.java`) code on Windows 11 x86_64.

## Rules

1. Target Windows 11 `x86_64`. Use `/` for paths, `~/` for user home path, and LF (`\n`) line endings in all text and `.java` files.
1. Prefix newly created standalone single-file `.java` scripts (run directly via `java 1.Run.java`) and non-package folders chronologically with an incrementing integer and a dot (`1.`, `2.`, `3.`, ...) in creation order, resetting to `1.` inside each folder. Declare an explicit `class` inside numbered single-file scripts (e.g., `class Run { ... }`), leave `package` folders and `javac`-compiled `public class` files unprefixed, and never renumber existing files or folders.
1. Fail fast: use guard clauses, bouncer pattern, early `return`, short-circuiting (`&&`, `||`), `Objects.requireNonNull(...)`, `assert`, and immediate unchecked exceptions (`IllegalStateException`, `IllegalArgumentException`, `UncheckedIOException`) so invalid states crash immediately. Ban silent fallbacks, `Optional.orElse(...)` masking failures, and defensive `try/catch` recovery.
1. Favor `continue`, `break`, `throw`, no nested `if`.
1. Handle bad case first, happy path later. Handle short path first, long path later.
1. Prefer relative paths; use absolute paths only as a last resort.
1. Omit all comments, Javadoc blocks, and notes (`//`, `/* */`, `/** */`). Let names and structure speak for themselves.
1. Format using 1TBS (One True Brace Style: `{`, `} else {`, `} catch (...) {` on the same line) and 2-space indentation.
1. Remove all blank lines between code lines. Ignore Google Java Format, Checkstyle, and Spotless rules.
1. Keep lines to 100 characters max (counting spaces); relax only for long URLs, text blocks, or deeply nested imports.
1. Write hex colors in lowercase (e.g., `🟦 #3b82f6`; in `.java` code, use only the lowercase hex string without swatches).
1. Log every major execution step (e.g., `System.out.println("step: ...")`).

## Example

```java
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
public class Main {
  static List<String> loadLines(String path) {
    Objects.requireNonNull(path, "path is null");
    System.out.println("step: read theme file");
    Path target = Path.of(path);
    if (!Files.exists(target)) {
      throw new IllegalStateException("missing file: " + path);
    }
    List<String> raw;
    try {
      raw = Files.readAllLines(target);
    } catch (IOException e) {
      throw new UncheckedIOException("failed to read file", e);
    }
    List<String> out = new ArrayList<>();
    for (String line : raw) {
      String trimmed = line.trim();
      if (trimmed.isEmpty()) {
        continue;
      }
      out.add(trimmed);
    }
    if (out.isEmpty()) {
      throw new IllegalStateException("empty file: " + path);
    }
    return out;
  }
  public static void main(String[] args) {
    System.out.println("step: init app");
    String accent = "#3b82f6";
    List<String> items = loadLines("assets/theme.txt");
    System.out.println("step: loaded " + items.size() + " items with " + accent);
  }
}
```

# Gotcha
- Never prefix `package` folders or `javac`-compiled `public class` `.java` files with `1.`.
- Never swallow checked exceptions in empty `catch` blocks; rethrow as `UncheckedIOException` or `RuntimeException`.
- Never put color swatch emojis inside `.java` source code unless part of user-facing output.
