classifid content --- only read *.o.md if I say so
===
tool --- all core CLI tools are installed — 7z, pwsh, ffmpeg, gh, rg, fd, dotnet, jdk, rustc cargo, uv for all python task, ghidra, etc. fail fast if you run into any missing tool
7z      C:/Program Files/7-Zip/7z.exe
pwsh    ~/AppData/Local/Microsoft/WindowsApps/pwsh.exe
ffmpeg  ~/z/6.ffmpeg/slop/install/latest/bin/ffmpeg.exe
gh      ~/AppData/Local/Programs/gh/bin/gh.exe
rg      ~/z/4.rg/slop/install/latest/bin/rg.exe
fd      ~/z/5.fd/slop/install/latest/bin/fd.exe
dotnet  ~/z/1.dotnet/slop/install/latest/dotnet.exe
java    ~/z/8.java/slop/install/latest/bin/java.exe
javac   ~/z/8.java/slop/install/latest/bin/javac.exe
rustc   ~/z/2.rust/slop/install/latest/cargo/bin/rustc.exe
cargo   ~/z/2.rust/slop/install/latest/cargo/bin/cargo.exe
uv      ~/z/3.uv.python/slop/install/latest/uv.exe
uvx     ~/z/3.uv.python/slop/install/latest/uvx.exe
python  ~/AppData/Local/Microsoft/WindowsApps/python.exe
ghidrarun       ~/z/9.ghidra/slop/install/latest/ghidraRun.bat
analyzeHeadless ~/z/9.ghidra/slop/install/latest/support/analyzeHeadless.bat
blender C:/Program Files/Blender Foundation/Blender 5.2/blender.exe
git     C:/Program Files/Git/cmd/git.exe
===
skill-load --- Always load matching skills when I ask you why, what for, how to, or to plan, do, review, refactor, audit, check, test, look, watch:
- powershell, ps1, pwsh -> load `ps1-dev`
- ghidra -> load `ghidra-dev` and `java-dev`
- java -> load `java-dev`
- python, py -> load `py-dev`
- rust, cargo -> load `rs-dev`
- Also load any other relevant skill automatically when it fits the task.
code to make user (e.g., customer, player, gamer) fail fast