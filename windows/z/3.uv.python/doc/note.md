C:\Users\khanh\AppData\Local\uv
C:\Users\khanh\.local\bin\

# fuck these
## uv bloat
%APPDATA%\uv, %LOCALAPPDATA%\uv, and %USERPROFILE%\.local\bin
## windows bloat 
C:\Users\khanh\AppData\Local\Microsoft\WindowsApps\python.exe
C:\Users\khanh\AppData\Local\Microsoft\WindowsApps\python3.exe

## dannling
except "C:\Users\khanh\z" and its sibling junction. hunt down any dotnet nuget , rust cargo , python pip still dangling on my machine
 "C:\Users\khanh\.dotnet",
  "C:\Users\khanh\.nuget",
  "C:\Users\khanh\AppData\Local\NuGet",
  "C:\Users\khanh\AppData\Roaming\NuGet",
  "C:\Users\khanh\AppData\Local\Python"