---
name: master-dev
description: ALWAYS load first for any local coding, scripting, probing, reverse-engineering, asset export, file layout, or CLI task on Windows; contains the automatic skill routing table, installed CLI tool paths, fail-fast philosophy, 60s timeout policy, and *.o.md access ban.
---
### 1. Core Philosophy: Always Fail Fast

- Fail fast in all workflows, scripts, and tooling. Surface errors immediately rather than silently falling back or masking failures.
- Write application and user-facing code so the end user (e.g., customer, player, gamer) also fails fast when preconditions or states are invalid.

### 2. Classified Content

- Never read `*.o.md` files unless the user explicitly instructs you to read them.

### 3. Installed CLI Tools

All core CLI tools are pre-installed on this machine. Use `uv` for all Python tasks, and fail fast if any required tool is missing.

- Always invoke CLI tools directly by their bare command name, omitting the `.exe` extension (e.g., `rg`, `uv`, `git`, `7z`), rather than using their full absolute path.

```tsv
tool	path
sound_tower	I:/=/10.setting/=/z/16.sound_tower/slop/install/latest/bin/sound_tower-windows-x86_64/sound_tower.exe
7z	C:/Program Files/7-Zip/7z.exe
pwsh	I:/=/10.setting/=/z/14.pwsh/slop/install/latest/bin/pwsh.exe
ffmpeg	I:/=/10.setting/=/z/6.ffmpeg/slop/install/latest/bin/ffmpeg.exe
gh	~/AppData/Local/Programs/gh/bin/gh.exe
rg	I:/=/10.setting/=/z/4.rg/slop/install/latest/bin/rg.exe
fd	I:/=/10.setting/=/z/5.fd/slop/install/latest/bin/fd.exe
dotnet	I:/=/10.setting/=/z/1.dotnet/slop/install/latest/dotnet.exe
java	I:/=/10.setting/=/z/8.java/slop/install/latest/bin/java.exe
javac	I:/=/10.setting/=/z/8.java/slop/install/latest/bin/javac.exe
rustc	I:/=/10.setting/=/z/2.rust/slop/install/latest/cargo/bin/rustc.exe
cargo	I:/=/10.setting/=/z/2.rust/slop/install/latest/cargo/bin/cargo.exe
uv	I:/=/10.setting/=/z/3.uv.python/slop/install/latest/uv.exe
uvx	I:/=/10.setting/=/z/3.uv.python/slop/install/latest/uvx.exe
python	~/AppData/Local/Microsoft/WindowsApps/python.exe
ghidrarun	I:/=/10.setting/=/z/9.ghidra/slop/install/latest/ghidraRun.bat
analyzeHeadless	I:/=/10.setting/=/z/9.ghidra/slop/install/latest/support/analyzeHeadless.bat
blender	C:/Program Files/Blender Foundation/Blender 5.2/blender.exe
vgmstream-cli	I:/=/10.setting/=/z/15.vgmstream/slop/install/latest/bin/vgmstream-cli.exe
git	C:/Program Files/Git/cmd/git.exe
node	MISSING
npm	MISSING
```

### 4. Automatic Skill Routing

Always load matching skills (load the latest if the skill name has an optional `YYYY_MM_DD-` prefix) whenever the user asks why, what for, how to, or to plan, do, review, refactor, audit, check, test, look, or watch:

* Creating a new skill -> load `new-skill`
* Creating or organizing scripts, stage folders, outputs (`out/`), discovery probes (`recon/`), or file numbering in any language -> load `project-layout`
* Creating a GitHub repository -> load `create-github-repo`
* Publishing an existing local folder to GitHub -> load `publish-github`
* PowerShell, `ps1`, `pwsh` -> load `ps1-dev`
* Ghidra -> load `ghidra-dev` and `java-dev`
* Java -> load `java-dev`
* Python, `py` -> load `py-dev`
* Rust, `cargo` -> load `rs-dev`
* Bevy, `bevy_ui`, `ComputedNode`, `ScrollPosition`, Bevy layout/DPI -> load `bevy-dev`
* C#, `.cs`, `dotnet` -> load `cs-dev`
* JavaScript, `.js`, `.mjs`, `.cjs` -> load `js-dev`
* Bevy/Rapier cloth, hair, breast, flesh, skirt, ribbon, or deformable/soft-body physics -> load `bevy-rapier-soft`
* Bulk exports, asset pipelines, downloads, builds, scrapers, or any task that processes many items or risks hitting a 60s timeout -> load `long-job`
* Load any other relevant skill automatically when it fits the task (such as `ps1-pack`).

### 5. Timeout Handling (60s Limit)

If a task times out at 60s:

1. Edit the task or script to run a bounded smoke test that completes successfully within 10s.
2. Verify the 10s smoke run succeeds.
3. Tell the user to clean the smoke-run output and rerun the full job themselves.

### 6. Dependencies and Ground-Truth Sources

- Install and consume official online packages (crates, NuGet, PyPI, etc.) the normal way through standard package managers.
- Leave `~/=read/1.dep/` and `~/=read/3.guide/` directories strictly as read-only ground-truth reference material (`README.md`, examples, guides, documentation, and source inspection) rather than modifying or vendoring them directly.
- Whenever a task involves writing, migrating, debugging, planning, auditing, reviewing, or analyzing a framework or domain that has a curated guide in `~/=read/3.guide/`, check the matching guide(s) in `~/=read/3.guide/` **first** (before or alongside raw source inspection in `~/=read/1.dep/`) so version-specific features, opt-in crates, and gotchas are not missed by targeted source greps.

## Gotchas

- Do not silently fall back to `pip` or system `python` when `uv` is expected for Python tasks.
- Do not open or inspect `*.o.md` files proactively during codebase exploration; wait for explicit user permission.
- Treat `master-dev` (Section 4) as the single source of truth for skill-loading rules rather than relying on individual skill descriptions; load matching skills as soon as a domain or task is identified.
