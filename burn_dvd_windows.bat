@echo off
REM Windows DVD Burning Script for Windows Disk Imager
REM This script helps burn the ISO files to DVD from Windows

echo Windows Disk Imager - DVD Burning Helper
echo ========================================
echo.

REM Check if ISO files exist
if not exist "windows-disk-imager-hybrid.iso" (
    if not exist "windows-disk-imager.iso" (
        echo ERROR: No ISO files found!
        echo Please run the create_bootable_media.sh script first to create ISO files.
        pause
        exit /b 1
    )
)

echo Available ISO files:
if exist "windows-disk-imager-hybrid.iso" (
    echo [1] windows-disk-imager-hybrid.iso (BIOS + UEFI - Recommended)
)
if exist "windows-disk-imager.iso" (
    echo [2] windows-disk-imager.iso (BIOS only)
)
if exist "windows-disk-imager-uefi.iso" (
    echo [3] windows-disk-imager-uefi.iso (UEFI only)
)

echo.
set /p choice="Select ISO file (1-3): "

if "%choice%"=="1" (
    set iso_file=windows-disk-imager-hybrid.iso
) else if "%choice%"=="2" (
    set iso_file=windows-disk-imager.iso
) else if "%choice%"=="3" (
    set iso_file=windows-disk-imager-uefi.iso
) else (
    echo Invalid choice!
    pause
    exit /b 1
)

echo.
echo Selected: %iso_file%
echo.

REM Check if file exists
if not exist "%iso_file%" (
    echo ERROR: Selected ISO file not found!
    pause
    exit /b 1
)

echo Instructions for burning DVD:
echo =============================
echo.
echo 1. Insert a blank DVD into your DVD writer
echo 2. Use one of these methods to burn the ISO:
echo.
echo    Method 1 - Windows Built-in (Windows 7+):
echo    - Right-click on %iso_file%
echo    - Select "Burn disc image"
echo    - Follow the wizard
echo.
echo    Method 2 - Third-party software:
echo    - Use ImgBurn, CDBurnerXP, or similar
echo    - Select "Burn Image" or "Write Image"
echo    - Choose %iso_file%
echo    - Set burn speed to 4x or slower for reliability
echo.
echo    Method 3 - Command line (if you have ImgBurn):
echo    - "C:\Program Files\ImgBurn\ImgBurn.exe" /MODE WRITE /SRC "%iso_file%" /DEST E: /START
echo.

echo After burning:
echo - Test the DVD by booting from it
echo - The Windows Disk Imager should start automatically
echo - If it doesn't auto-start, look for the desktop shortcut
echo.

pause
