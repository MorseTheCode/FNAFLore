@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"

echo ======================================================================
echo   SHOW2 - STUDIO MASTER RESTORATION (ADVANCED FILTER CHAIN)
echo ======================================================================
echo.

:: 1. Check if ffmpeg is available (local folder or PATH)
set "FFMPEG_BIN=ffmpeg"

if exist "%~dp0ffmpeg.exe" (
    set "FFMPEG_BIN=%~dp0ffmpeg.exe"
    goto :FFMPEG_FOUND
)

where ffmpeg >nul 2>&1
if %ERRORLEVEL% equ 0 (
    goto :FFMPEG_FOUND
)

:: 2. FFmpeg not found: prompt user
echo [NOTICE] FFmpeg is required to restore this audio file, but it was
echo          not detected on your system.
echo.
set /p "INSTALL_CHOICE=Would you like to automatically download and install portable FFmpeg now? (Y/N): "

if /i not "!INSTALL_CHOICE!"=="Y" (
    echo.
    echo [CANCELLED] FFmpeg installation declined.
    echo FFmpeg is required to process this audio. Exiting.
    echo.
    pause
    exit /b 1
)

echo.
echo Installing FFmpeg...

:: Try winget first if available
where winget >nul 2>&1
if %ERRORLEVEL% equ 0 (
    echo Using Windows Package Manager (winget) to install Gyan.FFmpeg...
    winget install --id Gyan.FFmpeg -e --accept-source-agreements --accept-package-agreements
    where ffmpeg >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        goto :FFMPEG_FOUND
    )
)

:: Fallback / direct portable download via PowerShell
echo Downloading portable FFmpeg to this folder...
powershell -NoProfile -Command ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; " ^
    "$zipPath = Join-Path '%~dp0' 'ffmpeg_setup.zip'; " ^
    "$tempDir = Join-Path '%~dp0' 'ffmpeg_temp'; " ^
    "Write-Host 'Downloading FFmpeg zip package...'; " ^
    "Invoke-WebRequest -Uri 'https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip' -OutFile $zipPath; " ^
    "Write-Host 'Extracting ffmpeg.exe...'; " ^
    "Expand-Archive -Path $zipPath -DestinationPath $tempDir -Force; " ^
    "$exe = Get-ChildItem -Path $tempDir -Filter 'ffmpeg.exe' -Recurse | Select-Object -First 1; " ^
    "if ($exe) { Copy-Item -Path $exe.FullName -Destination '%~dp0' -Force }; " ^
    "Remove-Item -Path $tempDir, $zipPath -Recurse -Force; " ^
    "Write-Host 'FFmpeg installed to local folder.'"

if exist "%~dp0ffmpeg.exe" (
    set "FFMPEG_BIN=%~dp0ffmpeg.exe"
    goto :FFMPEG_FOUND
)

echo [ERROR] Automatic installation could not be completed.
echo Please manually install FFmpeg with librubberband and add it to your PATH.
echo.
pause
exit /b 1

:FFMPEG_FOUND
echo.
echo [OK] FFmpeg detected: !FFMPEG_BIN!
echo.
echo Applying Studio Master Filter Chain:
echo   [1] Infrasonic 30Hz High-Pass (removes DC rumble while preserving Baby's F0)
echo   [2] Laminar Rubberband Pitch Shift (5.71x) + Tempo Match (0.970)
echo   [3] 5-Band Surgical EQ (Mud cut, F0 boost, boxiness dip, intelligibility + presence)
echo   [4] 8.5kHz Low-Pass Ceiling (strips transposed MP3 quantization hiss)
echo   [5] Dynamic Audio Normalizer (DynAudNorm smooth broadcast leveling)
echo   [6] True Peak Ceiling Limiter (-0.5 dBFS)
echo.

set "AF_CHAIN=highpass=f=30:poles=2,rubberband=pitch=5.71:tempo=0.970:transients=mixed:detector=compound:phase=laminar:window=short:smoothing=on:pitchq=quality,equalizer=f=180:width_type=q:width=1.5:g=-4.5,equalizer=f=260:width_type=q:width=2.0:g=2.5,equalizer=f=750:width_type=q:width=1.5:g=-2.5,equalizer=f=2800:width_type=q:width=1.2:g=4.0,equalizer=f=6500:width_type=q:width=1.5:g=3.0,lowpass=f=8500:poles=2,dynaudnorm=f=100:g=11:p=0.95:m=8.0:r=0.9,alimiter=limit=-0.5dB"

"!FFMPEG_BIN!" -y -i "show2.wav" -af "!AF_CHAIN!" "show2_restored_master_studio.wav"

if %ERRORLEVEL% equ 0 (
    echo.
    echo ======================================================================
    echo [SUCCESS] Studio Master audio created: show2_restored_master_studio.wav
    echo ======================================================================
) else (
    echo.
    echo [ERROR] FFmpeg failed during processing.
)

echo.
pause
