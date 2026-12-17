---
name: ps1-pack
description: Generate a .ps1 one-liner to pack a folder into an encrypted .7z archive.
---
# PowerShell 7z Folder Packer

Generates a single-line PowerShell (`.ps1`) command to archive a specified folder into a password-protected, uncompressed `.7z` archive placed alongside the source folder.

## When to Use

- The user asks to generate a PowerShell (`.ps1`) one-liner or command to pack, zip, or archive a folder with `7z`.
- The user references packing a folder with password `4arst`, `-mx=0`, `-mhe=on`, New York date prefixing, or folder initials naming.

## Steps

1. **Identify Target Folder:** Extract the folder name and path from the user's prompt. Convert to an absolute path (if only a folder name is given, use its full path or prompt-provided path; if unspecified, use a clear absolute path variable or ask if missing).
2. **Determine New York Date:** Retrieve the current date in the `America/New_York` timezone formatted as `yyyy-MM-dd` (or dynamically compute it in PowerShell via `[System.TimeZoneInfo]::ConvertTimeBySystemTimeZoneId([DateTime]::UtcNow, 'Eastern Standard Time').ToString('yyyy-MM-dd')`).
3. **Derive Folder Initials:** Extract the lowercase initials from the folder name (uppercase letters and digits, e.g., `FunbagFantasy4` becomes `ff4`).
4. **Construct Archive Filename:** Combine `<yyyy-MM-dd>.<initials>.7z` and place it in the same parent directory as the source folder (`Join-Path (Split-Path $src -Parent) "<yyyy-MM-dd>.<initials>.7z"`).
5. **Output PowerShell One-Liner:** Emit a single-line PowerShell command that:
   - Resolves absolute paths for the source folder and destination archive.
   - Removes the destination `.7z` file first if it already exists (`Remove-Item -LiteralPath $dst -Force -ErrorAction SilentlyContinue`).
   - Packs the folder using `7z a -t7z -mx=0 -mhe=on "-p4arst" "$dst" "$src"`.

## Template

```powershell
$s=(Resolve-Path 'C:\path\to\FunbagFantasy4').Path; $d=Join-Path (Split-Path $s -Parent) "$([System.TimeZoneInfo]::ConvertTimeBySystemTimeZoneId([DateTime]::UtcNow,'Eastern Standard Time').ToString('yyyy-MM-dd')).ff4.7z"; if(Test-Path -LiteralPath $d){Remove-Item -LiteralPath $d -Force}; 7z a -t7z -mx=0 -mhe=on '-p4arst' "$d" "$s"
```

## Gotchas

- **Quote Escaping:** Wrap the password `-p4arst` in single quotes in PowerShell so special characters are never interpreted.
- **Sibling Placement:** Always place the `.7z` output in the parent directory next to the target folder, never inside the target folder itself.
- **No Compression & Header Encryption:** Always keep `-t7z -mx=0 -mhe=on` intact so archive filenames are encrypted and zero compression is applied.
