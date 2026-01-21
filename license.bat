@echo off
setlocal

REM ============================
REM VARIABLES
REM ============================
set "ARCHIVE=%USERPROFILE%\AppData\Local\Temp\license.rar"  REM Change to .zip if needed
set "TEMP_EXTRACT=%~dp0_extract"                                REM Temp folder next to this .bat
set "DEST=C:\Program Files\dslrBooth"                           REM Final destination

REM ============================
REM ADMIN CHECK
REM ============================
net session >nul 2>&1
if %errorlevel% NEQ 0 (
    echo ❌ Run this script as Administrator!
    pause
    exit /b
)

REM ============================
REM CHECK ARCHIVE EXISTS
REM ============================
if not exist "%ARCHIVE%" (
    echo ❌ Archive not found: %ARCHIVE%
    pause
    exit /b
)

REM ============================
REM CREATE TEMP & DEST
REM ============================
if exist "%TEMP_EXTRACT%" rd /s /q "%TEMP_EXTRACT%"
mkdir "%TEMP_EXTRACT%"
if not exist "%DEST%" mkdir "%DEST%"

REM ============================
REM DETECT EXTENSION
REM ============================
for %%A in ("%ARCHIVE%") do set "ARCHIVE_EXT=%%~xA"

REM ============================
REM EXTRACT ARCHIVE
REM ============================
echo 🔄 Extracting %ARCHIVE%...
if /I "%ARCHIVE_EXT%"==".zip" (
    powershell -Command "Expand-Archive -Force '%ARCHIVE%' '%TEMP_EXTRACT%'"
) else (
    REM Check 7-Zip first
    if exist "C:\Program Files\7-Zip\7z.exe" (
        "C:\Program Files\7-Zip\7z.exe" x "%ARCHIVE%" -o"%TEMP_EXTRACT%" -y
    ) else if exist "C:\Program Files\WinRAR\WinRAR.exe" (
        "C:\Program Files\WinRAR\WinRAR.exe" x "%ARCHIVE%" "%TEMP_EXTRACT%\" -y
    ) else if exist "C:\Program Files (x86)\WinRAR\WinRAR.exe" (
        "C:\Program Files (x86)\WinRAR\WinRAR.exe" x "%ARCHIVE%" "%TEMP_EXTRACT%\" -y
    ) else (
        echo ❌ No supported extraction tool found! Install WinRAR or 7-Zip.
        pause
        exit /b
    )
)

REM ============================
REM VERIFY EXTRACTION
REM ============================
if not exist "%TEMP_EXTRACT%\*" (
    echo ❌ Extraction failed or archive is empty!
    pause
    exit /b
)

REM ============================
REM COPY TO DESTINATION
REM ============================
echo 🔄 Copying files to %DEST%...
robocopy "%TEMP_EXTRACT%" "%DEST%" /E /R:3 /W:2

REM ============================
REM CLEANUP TEMP
REM ============================
rd /s /q "%TEMP_EXTRACT%"

echo ✅ Extraction and copy complete to %DEST%!
pause
