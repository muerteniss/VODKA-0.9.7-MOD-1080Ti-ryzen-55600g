@echo off
setlocal
rem ---------------------------------------------------------------
rem  Pascal (GTX 10) launcher for this package (v0.9.16.01-MOD).
rem
rem  First time:  Run-Pascal.cmd "F:\Games\YourGameFolder"
rem  After that:  Run-Pascal.cmd            (the folder is remembered)
rem ---------------------------------------------------------------

set "GAME=%~1"
rem set "LARP_RESOLUTION=%~2"

rem A folder, or the executable itself, or nothing (use the imported one).
if defined GAME (
    if exist "%GAME%\" (
        set "GAMEDIR=%GAME%"
    ) else (
        set "GAMEDIR=%~dp1"
    )
) else (
    if exist "%~dp0game-path.txt" (
        for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "(Get-Content '%~dp0game-path.txt' -Raw | ConvertFrom-Json).folder"`) do set "GAMEDIR=%%p"
    )
)

if not defined GAMEDIR (
    echo.
    echo   Usage: Run-Pascal.cmd "F:\Games\YourGameFolder"
    echo          or:  Run-Pascal.cmd "F:\Games\YourGameFolder\game_scarlett_master.exe"
    echo          or:  .\scripts\import-game.ps1 "F:\Games\YourGameFolder"   ^(once^)
    echo.
    pause
    exit /b 1
)

set "GAME_EXE=%GAMEDIR%\game_scarlett_master.exe"
if not exist "%GAME_EXE%" (
    echo   No game_scarlett_master.exe in "%GAMEDIR%"
    echo   Point this at the folder that holds it, or run .\scripts\import-game.ps1
    pause
    exit /b 1
)

rem --- paths (cache & saves) ---------------------------------------
set "LARP_DATA_DIR=%APPDATA%\app.skuza.vodka\data"
set "LARP_CACHE_DIR=%APPDATA%\app.skuza.vodka\cache"

rem --- runtimes beside the exe -------------------------------------
if exist "%~dp0fsr\amd_fidelityfx_loader_dx12.dll" set "LARP_FSR_PATH=%~dp0fsr"
if exist "%~dp0dlss\sl.interposer.dll" set "LARP_DLSS_PATH=%~dp0dlss"
if exist "%~dp0streamline\sl.interposer.dll" set "LARP_STREAMLINE_DIR=%~dp0streamline"

rem --- picture (controlled from settings.ini / F10 menu) -----------
rem set "LARP_UPSCALER=fsr"
rem set "LARP_UPSCALER_SCALE=1.0"
set "LARP_SHARPENING=0.5"
set "LARP_TEXTURE_DETAIL=0"
rem set "LARP_FRAME_GENERATOR=mvfg"
set "LARP_RAIN_FIX=1"
rem set "LARP_FRAME_GENERATION=3x"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=8"
set "LARP_SKIP_SHADOW_MESH=0"
rem set "LARP_FRAME_RATE=60"
rem set "LARP_REFLEX=boost"
rem set "LARP_DISPLAY_MODE=windowed"
set "LARP_PROMPTS=auto"
set "LARP_FIRST_PERSON=0"

rem --- light -------------------------------------------------------
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
set "LARP_AMBIENT_SPECULAR=0"
if exist "%~dp0ambient-live.txt" set "LARP_AMBIENT_LIVE=%~dp0ambient-live.txt"

rem --- no ray-tracing hardware (commented out to prevent chrome eyes)
rem set "LARP_SKIP_PIPELINES=f22a76fcb967ee59,b58eb3ca6ee46427,f607780aa8e502d0"

rem --- intro -------------------------------------------------------
set "LARP_SKIP_INTRO=1"

rem --- CPU 6C/12T (Ryzen 5 5600G) & VRAM GTX 1080 Ti ---------------
set "LARP_PLACEMENT=fast"
set "LARP_SUBRENDER_WORKERS=2"
set "LARP_HEAP_PASS_HELPERS=2"
set "LARP_IN_WORLD_PIPELINE_WORKERS=2"
set "LARP_THIN_PRIORITY=normal"
set "LARP_CARD_BUDGET=10240"
set "LARP_LAZY_PIPELINES=1"

rem --- diagnostics -------------------------------------------------
set "LARP_HITCH_MS=70"

if not defined VODKA_EXE set "VODKA_EXE=%~dp0vodka.exe"
"%VODKA_EXE%" run "%GAME_EXE%" --execute --console series-s
exit /b %ERRORLEVEL%
