@echo off
setlocal
rem ---------------------------------------------------------------
rem  Pascal (GTX 10) launcher for PascalVODKA MOD (v0.9.16.02-MOD)
rem  Tuned for NVIDIA GTX 10 (Pascal) & 6-core/12-thread CPUs
rem ---------------------------------------------------------------

set "HERE=%~dp0"
set "GAME=%~1"

if defined GAME (
    if exist "%GAME%\" (
        set "GAMEDIR=%GAME%"
    ) else (
        set "GAMEDIR=%~dp1"
    )
) else (
    if exist "%HERE%game-path.txt" (
        for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "(Get-Content '%HERE%game-path.txt' -Raw | ConvertFrom-Json).folder"`) do set "GAMEDIR=%%p"
    )
)

if not defined GAMEDIR (
    echo   Game folder not configured.
    echo   Run Install.cmd first or drag your game folder onto Run-Pascal.cmd.
    pause
    exit /b 1
)

set "GAME_EXE=%GAMEDIR%\game_scarlett_master.exe"
if not exist "%GAME_EXE%" (
    echo   No game_scarlett_master.exe in "%GAMEDIR%"
    pause
    exit /b 1
)

rem --- optional custom paths (defaults to %LOCALAPPDATA%\larp) -----
rem set "LARP_DATA_DIR=%HERE%data"
rem set "LARP_CACHE_DIR=%HERE%cache"

rem --- runtimes beside the exe -------------------------------------
if exist "%HERE%fsr\amd_fidelityfx_loader_dx12.dll" set "LARP_FSR_PATH=%HERE%fsr"
if exist "%HERE%xess\libxess.dll" set "LARP_XESS_PATH=%HERE%xess"
if exist "%HERE%dlss\sl.interposer.dll" set "LARP_DLSS_PATH=%HERE%dlss"
if exist "%HERE%streamline\sl.interposer.dll" set "LARP_STREAMLINE_DIR=%HERE%streamline"

rem --- picture (unlocked for live tuning in F10 menu) --------------
rem set "LARP_UPSCALER=xess"
rem set "LARP_UPSCALER_SCALE=0.58"
rem set "LARP_SHARPENING=0.5"
set "LARP_TEXTURE_DETAIL=0"
rem set "LARP_FRAME_GENERATOR=xess"
set "LARP_RAIN_FIX=1"
rem set "LARP_FRAME_GENERATION=2x"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=8"
set "LARP_SKIP_SHADOW_MESH=0"
rem set "LARP_FRAME_RATE=off"
set "LARP_FRAME_PACING=1"
rem set "LARP_REFLEX=off"
rem set "LARP_DISPLAY_MODE=borderless"
set "LARP_PROMPTS=auto"
set "LARP_FIRST_PERSON=0"

rem --- lighting & anti-RT guards -----------------------------------
set "LARP_RT=off"
set "LARP_RT_WHOLE=0"
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
set "LARP_AMBIENT_SPECULAR=0"
set "LARP_EXP_AMBIENT_CLEAN=1"
if exist "%HERE%ambient-live.txt" set "LARP_AMBIENT_LIVE=%HERE%ambient-live.txt"

rem --- intro -------------------------------------------------------
set "LARP_SKIP_INTRO=1"

rem --- CPU (6C/12T) & VRAM (GTX 1080 Ti) tuning --------------------
set "LARP_PLACEMENT=fast"
set "LARP_SUBRENDER_WORKERS=2"
set "LARP_HEAP_PASS_HELPERS=2"
set "LARP_PIPELINE_WORKERS=2"
set "LARP_IN_WORLD_PIPELINE_WORKERS=1"
set "LARP_THIN_PRIORITY=above_normal"
set "LARP_CARD_BUDGET=10240"
set "LARP_LAZY_PIPELINES=1"

rem --- streaming v0.9.1 (high-speed driving stability) -------------
set "LARP_DSTORAGE_BARRIER_PRIO=1"
set "LARP_DSTORAGE_SHIELD=1"
set "LARP_STREAM_SPEED_RULE=soft"

rem --- diagnostics -------------------------------------------------
set "LARP_HITCH_MS=70"

if not defined VODKA_EXE set "VODKA_EXE=%HERE%vodka.exe"
"%VODKA_EXE%" run "%GAME_EXE%" --execute --console series-s
exit /b %ERRORLEVEL%
@echo off
setlocal
rem ---------------------------------------------------------------
rem  Pascal (GTX 10) launcher for PascalVODKA MOD (v0.9.16.02-MOD)
rem  Tuned for NVIDIA GTX 10 (Pascal) & 6-core/12-thread CPUs
rem ---------------------------------------------------------------

set "HERE=%~dp0"
set "GAME=%~1"

if defined GAME (
    if exist "%GAME%\" (
        set "GAMEDIR=%GAME%"
    ) else (
        set "GAMEDIR=%~dp1"
    )
) else (
    if exist "%HERE%game-path.txt" (
        for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "(Get-Content '%HERE%game-path.txt' -Raw | ConvertFrom-Json).folder"`) do set "GAMEDIR=%%p"
    )
)

if not defined GAMEDIR (
    echo   Game folder not configured.
    echo   Run Install.cmd first or drag your game folder onto Run-Pascal.cmd.
    pause
    exit /b 1
)

set "GAME_EXE=%GAMEDIR%\game_scarlett_master.exe"
if not exist "%GAME_EXE%" (
    echo   No game_scarlett_master.exe in "%GAMEDIR%"
    pause
    exit /b 1
)

rem --- optional custom paths (defaults to %LOCALAPPDATA%\larp) -----
rem set "LARP_DATA_DIR=%HERE%data"
rem set "LARP_CACHE_DIR=%HERE%cache"

rem --- runtimes beside the exe -------------------------------------
if exist "%HERE%fsr\amd_fidelityfx_loader_dx12.dll" set "LARP_FSR_PATH=%HERE%fsr"
if exist "%HERE%xess\libxess.dll" set "LARP_XESS_PATH=%HERE%xess"
if exist "%HERE%dlss\sl.interposer.dll" set "LARP_DLSS_PATH=%HERE%dlss"
if exist "%HERE%streamline\sl.interposer.dll" set "LARP_STREAMLINE_DIR=%HERE%streamline"

rem --- picture (unlocked for live tuning in F10 menu) --------------
rem set "LARP_UPSCALER=xess"
rem set "LARP_UPSCALER_SCALE=0.58"
rem set "LARP_SHARPENING=0.5"
set "LARP_TEXTURE_DETAIL=0"
rem set "LARP_FRAME_GENERATOR=xess"
set "LARP_RAIN_FIX=1"
rem set "LARP_FRAME_GENERATION=2x"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=8"
set "LARP_SKIP_SHADOW_MESH=0"
rem set "LARP_FRAME_RATE=off"
set "LARP_FRAME_PACING=1"
rem set "LARP_REFLEX=off"
rem set "LARP_DISPLAY_MODE=borderless"
set "LARP_PROMPTS=auto"
set "LARP_FIRST_PERSON=0"

rem --- lighting & anti-RT guards -----------------------------------
set "LARP_RT=off"
set "LARP_RT_WHOLE=0"
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
set "LARP_AMBIENT_SPECULAR=0"
set "LARP_EXP_AMBIENT_CLEAN=1"
if exist "%HERE%ambient-live.txt" set "LARP_AMBIENT_LIVE=%HERE%ambient-live.txt"

rem --- intro -------------------------------------------------------
set "LARP_SKIP_INTRO=1"

rem --- CPU (6C/12T) & VRAM (GTX 1080 Ti) tuning --------------------
set "LARP_PLACEMENT=fast"
set "LARP_SUBRENDER_WORKERS=2"
set "LARP_HEAP_PASS_HELPERS=2"
set "LARP_PIPELINE_WORKERS=2"
set "LARP_IN_WORLD_PIPELINE_WORKERS=1"
set "LARP_THIN_PRIORITY=above_normal"
set "LARP_CARD_BUDGET=10240"
set "LARP_LAZY_PIPELINES=1"

rem --- streaming v0.9.1 (high-speed driving stability) -------------
set "LARP_DSTORAGE_BARRIER_PRIO=1"
set "LARP_DSTORAGE_SHIELD=1"
set "LARP_STREAM_SPEED_RULE=soft"

rem --- diagnostics -------------------------------------------------
set "LARP_HITCH_MS=70"

if not defined VODKA_EXE set "VODKA_EXE=%HERE%vodka.exe"
"%VODKA_EXE%" run "%GAME_EXE%" --execute --console series-s
exit /b %ERRORLEVEL%
@echo off
setlocal
rem ---------------------------------------------------------------
rem  Pascal (GTX 10) launcher for PascalVODKA MOD (v0.9.16.02-MOD)
rem  Tuned for NVIDIA GTX 10 (Pascal) & 6-core/12-thread CPUs
rem ---------------------------------------------------------------

set "HERE=%~dp0"
set "GAME=%~1"

if defined GAME (
    if exist "%GAME%\" (
        set "GAMEDIR=%GAME%"
    ) else (
        set "GAMEDIR=%~dp1"
    )
) else (
    if exist "%HERE%game-path.txt" (
        for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "(Get-Content '%HERE%game-path.txt' -Raw | ConvertFrom-Json).folder"`) do set "GAMEDIR=%%p"
    )
)

if not defined GAMEDIR (
    echo   Game folder not configured.
    echo   Run Install.cmd first or drag your game folder onto Run-Pascal.cmd.
    pause
    exit /b 1
)

set "GAME_EXE=%GAMEDIR%\game_scarlett_master.exe"
if not exist "%GAME_EXE%" (
    echo   No game_scarlett_master.exe in "%GAMEDIR%"
    pause
    exit /b 1
)

rem --- optional custom paths (defaults to %LOCALAPPDATA%\larp) -----
rem set "LARP_DATA_DIR=%HERE%data"
rem set "LARP_CACHE_DIR=%HERE%cache"

rem --- runtimes beside the exe -------------------------------------
if exist "%HERE%fsr\amd_fidelityfx_loader_dx12.dll" set "LARP_FSR_PATH=%HERE%fsr"
if exist "%HERE%xess\libxess.dll" set "LARP_XESS_PATH=%HERE%xess"
if exist "%HERE%dlss\sl.interposer.dll" set "LARP_DLSS_PATH=%HERE%dlss"
if exist "%HERE%streamline\sl.interposer.dll" set "LARP_STREAMLINE_DIR=%HERE%streamline"

rem --- picture (unlocked for live tuning in F10 menu) --------------
rem set "LARP_UPSCALER=xess"
rem set "LARP_UPSCALER_SCALE=0.58"
rem set "LARP_SHARPENING=0.5"
set "LARP_TEXTURE_DETAIL=0"
rem set "LARP_FRAME_GENERATOR=xess"
set "LARP_RAIN_FIX=1"
rem set "LARP_FRAME_GENERATION=2x"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=8"
set "LARP_SKIP_SHADOW_MESH=0"
rem set "LARP_FRAME_RATE=off"
set "LARP_FRAME_PACING=1"
rem set "LARP_REFLEX=off"
rem set "LARP_DISPLAY_MODE=borderless"
set "LARP_PROMPTS=auto"
set "LARP_FIRST_PERSON=0"

rem --- lighting & anti-RT guards -----------------------------------
set "LARP_RT=off"
set "LARP_RT_WHOLE=0"
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
set "LARP_AMBIENT_SPECULAR=0"
set "LARP_EXP_AMBIENT_CLEAN=1"
if exist "%HERE%ambient-live.txt" set "LARP_AMBIENT_LIVE=%HERE%ambient-live.txt"

rem --- intro -------------------------------------------------------
set "LARP_SKIP_INTRO=1"

rem --- CPU (6C/12T) & VRAM (GTX 1080 Ti) tuning --------------------
set "LARP_PLACEMENT=fast"
set "LARP_SUBRENDER_WORKERS=2"
set "LARP_HEAP_PASS_HELPERS=2"
set "LARP_PIPELINE_WORKERS=2"
set "LARP_IN_WORLD_PIPELINE_WORKERS=1"
set "LARP_THIN_PRIORITY=above_normal"
set "LARP_CARD_BUDGET=10240"
set "LARP_LAZY_PIPELINES=1"

rem --- streaming v0.9.1 (high-speed driving stability) -------------
set "LARP_DSTORAGE_BARRIER_PRIO=1"
set "LARP_DSTORAGE_SHIELD=1"
set "LARP_STREAM_SPEED_RULE=soft"

rem --- diagnostics -------------------------------------------------
set "LARP_HITCH_MS=70"

if not defined VODKA_EXE set "VODKA_EXE=%HERE%vodka.exe"
"%VODKA_EXE%" run "%GAME_EXE%" --execute --console series-s
exit /b %ERRORLEVEL%
@echo off
setlocal
rem ---------------------------------------------------------------
rem  Pascal (GTX 10) launcher for PascalVODKA MOD (v0.9.16.02-MOD)
rem  Tuned for NVIDIA GTX 10 (Pascal) & 6-core/12-thread CPUs
rem ---------------------------------------------------------------

set "HERE=%~dp0"
set "GAME=%~1"

if defined GAME (
    if exist "%GAME%\" (
        set "GAMEDIR=%GAME%"
    ) else (
        set "GAMEDIR=%~dp1"
    )
) else (
    if exist "%HERE%game-path.txt" (
        for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "(Get-Content '%HERE%game-path.txt' -Raw | ConvertFrom-Json).folder"`) do set "GAMEDIR=%%p"
    )
)

if not defined GAMEDIR (
    echo   Game folder not configured.
    echo   Run Install.cmd first or drag your game folder onto Run-Pascal.cmd.
    pause
    exit /b 1
)

set "GAME_EXE=%GAMEDIR%\game_scarlett_master.exe"
if not exist "%GAME_EXE%" (
    echo   No game_scarlett_master.exe in "%GAMEDIR%"
    pause
    exit /b 1
)

rem --- optional custom paths (defaults to %LOCALAPPDATA%\larp) -----
rem set "LARP_DATA_DIR=%HERE%data"
rem set "LARP_CACHE_DIR=%HERE%cache"

rem --- runtimes beside the exe -------------------------------------
if exist "%HERE%fsr\amd_fidelityfx_loader_dx12.dll" set "LARP_FSR_PATH=%HERE%fsr"
if exist "%HERE%xess\libxess.dll" set "LARP_XESS_PATH=%HERE%xess"
if exist "%HERE%dlss\sl.interposer.dll" set "LARP_DLSS_PATH=%HERE%dlss"
if exist "%HERE%streamline\sl.interposer.dll" set "LARP_STREAMLINE_DIR=%HERE%streamline"

rem --- picture (unlocked for live tuning in F10 menu) --------------
rem set "LARP_UPSCALER=xess"
rem set "LARP_UPSCALER_SCALE=0.58"
rem set "LARP_SHARPENING=0.5"
set "LARP_TEXTURE_DETAIL=0"
rem set "LARP_FRAME_GENERATOR=xess"
set "LARP_RAIN_FIX=1"
rem set "LARP_FRAME_GENERATION=2x"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=8"
set "LARP_SKIP_SHADOW_MESH=0"
rem set "LARP_FRAME_RATE=off"
set "LARP_FRAME_PACING=1"
rem set "LARP_REFLEX=off"
rem set "LARP_DISPLAY_MODE=borderless"
set "LARP_PROMPTS=auto"
set "LARP_FIRST_PERSON=0"

rem --- lighting & anti-RT guards -----------------------------------
set "LARP_RT=off"
set "LARP_RT_WHOLE=0"
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
set "LARP_AMBIENT_SPECULAR=0"
set "LARP_EXP_AMBIENT_CLEAN=1"
if exist "%HERE%ambient-live.txt" set "LARP_AMBIENT_LIVE=%HERE%ambient-live.txt"

rem --- intro -------------------------------------------------------
set "LARP_SKIP_INTRO=1"

rem --- CPU (6C/12T) & VRAM (GTX 1080 Ti) tuning --------------------
set "LARP_PLACEMENT=fast"
set "LARP_SUBRENDER_WORKERS=2"
set "LARP_HEAP_PASS_HELPERS=2"
set "LARP_PIPELINE_WORKERS=2"
set "LARP_IN_WORLD_PIPELINE_WORKERS=1"
set "LARP_THIN_PRIORITY=above_normal"
set "LARP_CARD_BUDGET=10240"
set "LARP_LAZY_PIPELINES=1"

rem --- streaming v0.9.1 (high-speed driving stability) -------------
set "LARP_DSTORAGE_BARRIER_PRIO=1"
set "LARP_DSTORAGE_SHIELD=1"
set "LARP_STREAM_SPEED_RULE=soft"

rem --- diagnostics -------------------------------------------------
set "LARP_HITCH_MS=70"

if not defined VODKA_EXE set "VODKA_EXE=%HERE%vodka.exe"
"%VODKA_EXE%" run "%GAME_EXE%" --execute --console series-s
exit /b %ERRORLEVEL%
@echo off
setlocal
rem ---------------------------------------------------------------
rem  Pascal (GTX 10) launcher for PascalVODKA MOD (v0.9.16.02-MOD)
rem  Tuned for NVIDIA GTX 10 (Pascal) & 6-core/12-thread CPUs
rem ---------------------------------------------------------------

set "HERE=%~dp0"
set "GAME=%~1"

if defined GAME (
    if exist "%GAME%\" (
        set "GAMEDIR=%GAME%"
    ) else (
        set "GAMEDIR=%~dp1"
    )
) else (
    if exist "%HERE%game-path.txt" (
        for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "(Get-Content '%HERE%game-path.txt' -Raw | ConvertFrom-Json).folder"`) do set "GAMEDIR=%%p"
    )
)

if not defined GAMEDIR (
    echo   Game folder not configured.
    echo   Run Install.cmd first or drag your game folder onto Run-Pascal.cmd.
    pause
    exit /b 1
)

set "GAME_EXE=%GAMEDIR%\game_scarlett_master.exe"
if not exist "%GAME_EXE%" (
    echo   No game_scarlett_master.exe in "%GAMEDIR%"
    pause
    exit /b 1
)

rem --- optional custom paths (defaults to %LOCALAPPDATA%\larp) -----
rem set "LARP_DATA_DIR=%HERE%data"
rem set "LARP_CACHE_DIR=%HERE%cache"

rem --- runtimes beside the exe -------------------------------------
if exist "%HERE%fsr\amd_fidelityfx_loader_dx12.dll" set "LARP_FSR_PATH=%HERE%fsr"
if exist "%HERE%xess\libxess.dll" set "LARP_XESS_PATH=%HERE%xess"
if exist "%HERE%dlss\sl.interposer.dll" set "LARP_DLSS_PATH=%HERE%dlss"
if exist "%HERE%streamline\sl.interposer.dll" set "LARP_STREAMLINE_DIR=%HERE%streamline"

rem --- picture (unlocked for live tuning in F10 menu) --------------
rem set "LARP_UPSCALER=xess"
rem set "LARP_UPSCALER_SCALE=0.58"
rem set "LARP_SHARPENING=0.5"
set "LARP_TEXTURE_DETAIL=0"
rem set "LARP_FRAME_GENERATOR=xess"
set "LARP_RAIN_FIX=1"
rem set "LARP_FRAME_GENERATION=2x"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=8"
set "LARP_SKIP_SHADOW_MESH=0"
rem set "LARP_FRAME_RATE=off"
set "LARP_FRAME_PACING=1"
rem set "LARP_REFLEX=off"
rem set "LARP_DISPLAY_MODE=borderless"
set "LARP_PROMPTS=auto"
set "LARP_FIRST_PERSON=0"

rem --- lighting & anti-RT guards -----------------------------------
set "LARP_RT=off"
set "LARP_RT_WHOLE=0"
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
set "LARP_AMBIENT_SPECULAR=0"
set "LARP_EXP_AMBIENT_CLEAN=1"
if exist "%HERE%ambient-live.txt" set "LARP_AMBIENT_LIVE=%HERE%ambient-live.txt"

rem --- intro -------------------------------------------------------
set "LARP_SKIP_INTRO=1"

rem --- CPU (6C/12T) & VRAM (GTX 1080 Ti) tuning --------------------
set "LARP_PLACEMENT=fast"
set "LARP_SUBRENDER_WORKERS=2"
set "LARP_HEAP_PASS_HELPERS=2"
set "LARP_PIPELINE_WORKERS=2"
set "LARP_IN_WORLD_PIPELINE_WORKERS=1"
set "LARP_THIN_PRIORITY=above_normal"
set "LARP_CARD_BUDGET=10240"
set "LARP_LAZY_PIPELINES=1"

rem --- streaming v0.9.1 (high-speed driving stability) -------------
set "LARP_DSTORAGE_BARRIER_PRIO=1"
set "LARP_DSTORAGE_SHIELD=1"
set "LARP_STREAM_SPEED_RULE=soft"

rem --- diagnostics -------------------------------------------------
set "LARP_HITCH_MS=70"

if not defined VODKA_EXE set "VODKA_EXE=%HERE%vodka.exe"
"%VODKA_EXE%" run "%GAME_EXE%" --execute --console series-s
exit /b %ERRORLEVEL%
