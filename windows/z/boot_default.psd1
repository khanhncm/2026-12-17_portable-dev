@{
  z_root = '.'
  root_links = @('~/=', '~/=read')
  vscode_junctions = @{
    '2.vscode' = '13-vscode/slop/install/latest/data/user-data/User'
    '6.insider' = '12-insider/slop/install/latest/data/user-data/User'
  }
  system_cmds = @('7z', 'gh', 'blender', 'git', 'node', 'npm')
  tools = @{
    '0-script' = @{
      verify = @('0-script/vet')
      bins = @('0-script/vet')
    }
    '1-dotnet' = @{
      verify = @('1-dotnet/slop/install/latest/dotnet.exe')
      ensure_dirs = @(
        '1-dotnet/slop/install/dotnet-home'
        '1-dotnet/slop/install/nuget/packages'
        '1-dotnet/slop/install/nuget/v3-cache'
        '1-dotnet/slop/install/nuget/plugins-cache'
        '1-dotnet/slop/install/nuget/temp'
        '1-dotnet/slop/install/dotnet-home/.dotnet/tools'
      )
      bins = @(
        '1-dotnet/slop/install/latest'
        '1-dotnet/slop/install/dotnet-home/.dotnet/tools'
      )
      cmds = @('dotnet')
      env = @{
        DOTNET_ROOT = '%Z_HOME%/1-dotnet/slop/install/latest'
        DOTNET_CLI_HOME = '%Z_HOME%/1-dotnet/slop/install/dotnet-home'
        DOTNET_CLI_TELEMETRY_OPTOUT = '1'
        DOTNET_SKIP_FIRST_TIME_EXPERIENCE = '1'
        DOTNET_NOLOGO = '1'
        DOTNET_MULTILEVEL_LOOKUP = '0'
        NUGET_PACKAGES = '%Z_HOME%/1-dotnet/slop/install/nuget/packages'
        NUGET_HTTP_CACHE_PATH = '%Z_HOME%/1-dotnet/slop/install/nuget/v3-cache'
        NUGET_PLUGINS_CACHE_PATH = '%Z_HOME%/1-dotnet/slop/install/nuget/plugins-cache'
        NUGET_SCRATCH = '%Z_HOME%/1-dotnet/slop/install/nuget/temp'
      }
    }
    '2-rust' = @{
      verify = @(
        '2-rust/slop/install/latest/rustup'
        '2-rust/slop/install/latest/cargo'
      )
      bins = @('2-rust/slop/install/latest/cargo/bin')
      cmds = @('rustc', 'cargo')
      env = @{
        RUSTUP_HOME = '%Z_HOME%/2-rust/slop/install/latest/rustup'
        CARGO_HOME = '%Z_HOME%/2-rust/slop/install/latest/cargo'
      }
    }
    '3-uv_python' = @{
      verify = @('3-uv_python/slop/install/latest/uv.exe')
      ensure_dirs = @(
        '3-uv_python/slop/install/uv-cache'
        '3-uv_python/slop/install/uv-python'
        '3-uv_python/slop/install/uv-tools'
        '3-uv_python/slop/install/uv-bin'
      )
      bins = @(
        '3-uv_python/slop/install/latest'
        '3-uv_python/slop/install/uv-bin'
      )
      cmds = @('uv', 'uvx', 'python')
      env = @{
        UV_CACHE_DIR = '%Z_HOME%/3-uv_python/slop/install/uv-cache'
        UV_PYTHON_INSTALL_DIR = '%Z_HOME%/3-uv_python/slop/install/uv-python'
        UV_PYTHON_BIN_DIR = '%Z_HOME%/3-uv_python/slop/install/uv-bin'
        UV_TOOL_DIR = '%Z_HOME%/3-uv_python/slop/install/uv-tools'
        UV_TOOL_BIN_DIR = '%Z_HOME%/3-uv_python/slop/install/uv-bin'
        UV_PYTHON_PREFERENCE = 'only-managed'
      }
    }
    '4-rg' = @{
      verify = @('4-rg/slop/install/latest/bin/rg.exe')
      bins = @('4-rg/slop/install/latest/bin')
      cmds = @('rg')
    }
    '5-fd' = @{
      verify = @('5-fd/slop/install/latest/bin/fd.exe')
      bins = @('5-fd/slop/install/latest/bin')
      cmds = @('fd')
    }
    '6-ffmpeg' = @{
      verify = @('6-ffmpeg/slop/install/latest/bin/ffmpeg.exe')
      bins = @('6-ffmpeg/slop/install/latest/bin')
      cmds = @('ffmpeg')
    }
    '7-winlibs' = @{
      verify = @('7-winlibs/slop/install/latest/mingw64/bin')
      bins = @('7-winlibs/slop/install/latest/mingw64/bin')
    }
    '8-java' = @{
      verify = @('8-java/slop/install/latest/bin/java.exe')
      bins = @('8-java/slop/install/latest/bin')
      cmds = @('java', 'javac')
      env = @{
        JAVA_HOME = '%Z_HOME%/8-java/slop/install/latest'
      }
    }
    '9-ghidra' = @{
      verify = @(
        '9-ghidra/slop/install/latest/ghidraRun.bat'
        '9-ghidra/slop/install/latest/support/analyzeHeadless.bat'
      )
      bins = @(
        '9-ghidra/slop/install/latest'
        '9-ghidra/slop/install/latest/support'
      )
      cmds = @('ghidrarun', 'analyzeHeadless')
    }
    '10-agy' = @{
      verify = @('10-agy/slop/install/latest/bin/agy.exe')
      bins = @('10-agy/slop/install/latest/bin')
    }
    '14-pwsh' = @{
      verify = @('14-pwsh/slop/install/latest/bin/pwsh.exe')
      bins = @('14-pwsh/slop/install/latest/bin')
      cmds = @('pwsh')
    }
    '15-vgmstream' = @{
      verify = @('15-vgmstream/slop/install/latest/bin/vgmstream-cli.exe')
      bins = @('15-vgmstream/slop/install/latest/bin')
      cmds = @('vgmstream-cli')
    }
    '16-sound_tower' = @{
      verify = @('16-sound_tower/slop/install/latest/bin/sound_tower-windows-x86_64/sound_tower.exe')
      bins = @('16-sound_tower/slop/install/latest/bin/sound_tower-windows-x86_64')
      cmds = @('sound_tower')
    }
  }
}
