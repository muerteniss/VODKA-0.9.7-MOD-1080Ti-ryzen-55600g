@echo off
setlocal
set "HERE=%~dp0"
set "GAME=%~1"
if not defined GAME set /p "GAME=Pega o arrastra la carpeta del juego: "
set "GAME=%GAME:"=%"
if not exist "%GAME%\game_scarlett_master.exe" (echo No encontrado & pause & exit /b 1)
powershell -NoProfile -Command "@{folder='%GAME%'}|ConvertTo-Json|Set-Content '%HERE%game-path.txt'"
if exist "%HERE%scripts\get-runtimes.ps1" powershell -NoProfile -ExecutionPolicy Bypass -File "%HERE%scripts\get-runtimes.ps1" -Components FSR,XeSS
set "D=%APPDATA%\app.skuza.vodka\data\7952987A"
if not exist "%D%" mkdir "%D%"
if not exist "%D%\settings.ini" ((echo [picture]&echo draw_scale = 80%%&echo upscaler = xess&echo upscaler_mode = balanced&echo frame_generator = xess&echo frame_generation = 2x&echo frame_rate = off&echo reflex = off&echo [untested]&echo directional_shadow_quality = medium&echo tessellation = medium&echo water_reflection_ssr = off&echo water_quality = low&echo water_lighting_quality = low&echo shadow_soft_shadows = high&echo shadow_grass_shadows = low&echo local_shadow_quality = low&echo shadow_long_shadows = off&echo reflection_quality = low)>"%D%\settings.ini")
if exist "%HERE%vodka.exe" "%HERE%vodka.exe" prepare-shaders "%GAME%" --pipelines
call "%HERE%Run-Pascal.cmd"


