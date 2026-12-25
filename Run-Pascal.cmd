@echo off
setlocal
rem ---------------------------------------------------------------
rem  Pascal (GTX 10) Launcher - v1.0-pascal-meshemu-layer
rem  Optimizado para GPUs NVIDIA GTX 10 (Pascal) + CPU 6C/12T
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
    echo   Arrastra la carpeta del juego sobre Run-Pascal.cmd o configura game-path.txt
    pause
    exit /b 1
)

set "GAME_EXE=%GAMEDIR%\game_scarlett_master.exe"
if not exist "%GAME_EXE%" (
    echo   No se encontro game_scarlett_master.exe en "%GAMEDIR%"
    pause
    exit /b 1
)

rem --- runtimes beside the exe -------------------------------------
if exist "%HERE%fsr\amd_fidelityfx_loader_dx12.dll" set "LARP_FSR_PATH=%HERE%fsr"
if exist "%HERE%xess\libxess.dll" set "LARP_XESS_PATH=%HERE%xess"
if exist "%HERE%dlss\sl.interposer.dll" set "LARP_DLSS_PATH=%HERE%dlss"
if exist "%HERE%streamline\sl.interposer.dll" set "LARP_STREAMLINE_DIR=%HERE%streamline"

rem --- picture -----------------------------------------------------
set "LARP_RESOLUTION=1920x1080"
rem rem set "LARP_TEXTURE_DETAIL=1"
set "LARP_RAIN_FIX=1"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=8"
set "LARP_SKIP_SHADOW_MESH=0"
set "LARP_TILED_SHADOWS=stripped"
set "LARP_FRAME_PACING=1"
set "LARP_PROMPTS=auto"
set "LARP_FIRST_PERSON=0"

rem --- light & anti-RT ---------------------------------------------
set "LARP_RT=off"
set "LARP_RT_WHOLE=0"
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
set "LARP_AMBIENT_SPECULAR=0"
set "LARP_EXP_AMBIENT_CLEAN=0"
if exist "%HERE%ambient-live.txt" set "LARP_AMBIENT_LIVE=%HERE%ambient-live.txt"

rem --- intro -------------------------------------------------------
set "LARP_SKIP_INTRO=1"

rem --- Optimizacion CPU + GTX 10 (Pascal) --------------------------
set "LARP_D16_BIAS=1"
set "LARP_STREAM_SPEED_RULE=soft"
set "LARP_DSTORAGE_BARRIER_PRIO=1"
set "LARP_DSTORAGE_SHIELD=1"
set "LARP_LOCK_SHARD=1"
set "LARP_LAZY_PIPELINES=1"
set "LARP_THIN_PRIORITY=above_normal"
set "LARP_THIN_THREADS=6"
set "LARP_SUBRENDER_WORKERS=2"
set "LARP_HEAP_PASS_HELPERS=2"
set "LARP_PIPELINE_WORKERS=2"
set "LARP_IN_WORLD_PIPELINE_WORKERS=1"
set "LARP_CARD_BUDGET=10240"
set "LARP_OPT_FEED_UNLOCKED=0"
set "LARP_COMPACT_TEXTURES=sync"
set "LARP_SHED_DXIL=1"

rem --- diagnostics -------------------------------------------------
set "LARP_HITCH_MS=70"

if not defined VODKA_EXE set "VODKA_EXE=%HERE%vodka.exe"
"%VODKA_EXE%" run "%GAME_EXE%" --execute --console series-s
exit /b %ERRORLEVEL%

