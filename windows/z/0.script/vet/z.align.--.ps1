param(                                                 # edit to add short comment every line of code to explain how it work. then use ./align.comment.ps1 to align it
  [string]$p = 'i:/2026-11-29.snowbreak.skip.logo.warning/ue4ss/Mods/1.skip.logo/Scripts/trash/main.lua', # Target file path to align comments in
  [int]$Column = 97                                    # Target 0-based column where '-- ' comments should start
)                                                      # End of parameter block
$lines = Get-Content $p                                # Read all lines from the target file
$out = foreach ($line in $lines) {                     # Process each line and collect output
  $idx = $line.IndexOf(' -- ')                         # Find the start index of the inline Lua comment
  if ($idx -ge 0) {                                    # Check if the line contains ' -- '
    $code = $line.Substring(0, $idx).TrimEnd()         # Extract the code part and trim trailing spaces
    $comment = $line.Substring($idx + 4)               # Extract the comment text after ' -- '
    if ($code.Length -lt $Column) {                    # If code is shorter than the target column
      $code.PadRight($Column) + '-- ' + $comment       # Pad code with spaces to align the comment
    } else {                                           # Otherwise code reaches or exceeds the target column
      $code + ' -- ' + $comment                        # Keep a single space before the comment
    }                                                  # End of length check
  } else {                                             # If the line has no inline ' -- ' comment
    $line                                              # Keep the line unchanged
  }                                                    # End of comment presence check
}                                                      # End of foreach loop
[System.IO.File]::WriteAllLines($p, $out)              # Write the aligned lines back to the target file
