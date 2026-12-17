---
name: java-dev
description: Java (.java) coding style, convention, folder structure.
---
# java-dev

## Rules

### 1. Target and Files

- Target Windows 11 on `x86_64`.
- Use forward slashes (`/`) for all file paths.
- Prefer relative paths; use absolute paths only as a last resort.
- End all text and `.java` files with LF (`\n`), never CRLF.
- Prefix newly created standalone single-file `.java` scripts (run directly via `java 1.Run.java`) and non-package folders chronologically with an incrementing integer and a dot (`1.`, `2.`, `3.`, ...) in creation order, resetting to `1.` inside each folder.
- Declare an explicit `class` inside numbered single-file `.java` scripts (e.g., `class Run { ... }`) so JDK source-file launchers do not derive an invalid class name from the numeric filename.
- Leave standard `package` folders and `javac`-compiled `public class` files unprefixed.
- Never renumber existing scripts or folders when refactoring or deleting, preserving the chronological timeline.

### 2. Control Flow and Error Handling

- Keep flow compact and flat using guard clauses, the bouncer pattern, early `return`, and short-circuiting (`&&`, `||`).
- Fail fast and crash the app immediately on invalid state or bad input. Use `Objects.requireNonNull(...)`, `assert`, and immediate unchecked exceptions (`IllegalStateException`, `IllegalArgumentException`, `UncheckedIOException`) instead of silent fallbacks, `Optional.orElse(...)` masking failures, or defensive recovery.
- Log every major execution step (e.g., `System.out.println("step: ...")`) so the last completed step before a crash is immediately clear.

### 3. Formatting and Style

- Omit all code comments, Javadoc comments, and notes (`//`, `/* */`, `/** */`). Let clear naming speak for itself.
- Ignore Google Java Format, Checkstyle, and Spotless conventions.
- Use 1TBS (One True Brace Style): place opening `{`, `} else {`, and `} catch (...) {` on the same line.
- Indent using 2 spaces.
- Use zero blank lines anywhere in the file. Every line of code sits directly against the next, relying on syntax highlighting for readability.
- Keep lines to 100 characters max (counting leading spaces). Treat this as a soft limit only for long URLs, text blocks, or deeply nested imports.

### 4. Hex Colors

- Always write hex color codes in lowercase (e.g., `"#1e90ff"`).
- In `.java` code, write only the lowercase hex string without swatches or comments.
- In chat messages, place a matching color swatch before the lowercase hex code (e.g., 🟦 `#1e90ff`).

## Example

```java
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Objects;
public class Main {
  static String loadTheme(String path) {
    Objects.requireNonNull(path, "path is null");
    System.out.println("step: validate theme path");
    Path target = Path.of(path);
    if (!Files.exists(target)) {
      throw new IllegalStateException("missing theme file: " + path);
    }
    System.out.println("step: read theme file");
    String raw;
    try {
      raw = Files.readString(target);
    } catch (IOException e) {
      throw new UncheckedIOException("failed to read theme", e);
    }
    String trimmed = raw.trim();
    if (trimmed.isEmpty()) {
      throw new IllegalStateException("theme file is empty: " + path);
    } else {
      System.out.println("step: theme loaded");
      return trimmed;
    }
  }
  public static void main(String[] args) {
    System.out.println("step: init app");
    String accent = "#1e90ff";
    String theme = loadTheme("assets/theme.txt");
    System.out.println("step: apply theme " + theme + " with " + accent);
  }
}
```

## Gotchas

- Do not leave blank lines between `package`, `import`, class declarations, methods, or blocks.
- Do not prefix `package` folders or `javac`-compiled `public class` `.java` files with `1.`, and do not renumber previously created scripts or folders.
- Do not add explanatory `//` comments or `/** */` Javadoc blocks, even for complex logic.
- Do not swallow checked exceptions in empty `catch` blocks or soften crashes with fallback defaults when a failure should terminate the app.
- Do not put color swatch emojis inside `.java` source code unless they are explicitly part of user-facing string output.
