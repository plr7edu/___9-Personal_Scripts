@echo off
setlocal enabledelayedexpansion

:: Store the original script directory
set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

:: Check if running as administrator
net session >nul 2>&1
if %errorLevel% == 0 (
    set "ADMIN_STATUS=[ADMIN]"
) else (
    set "ADMIN_STATUS="
)

:START
:: Set the file to move
set "FILE_TO_MOVE=Other.7z"

:: Set cache file location
set "CACHE_FILE=%SCRIPT_DIR%dir_cache.tmp"

:: Check if file exists
if not exist "%FILE_TO_MOVE%" (
    echo.
    powershell -Command "Write-Host 'ERROR: File \"%FILE_TO_MOVE%\" not found in the current directory.' -ForegroundColor Red"
    echo.
    echo [1] Try Again
    echo [2] Try With Admin
    echo [3] Exit
    echo.
    set /p choice="Select an option (1-3): "
    
    if "!choice!"=="1" goto :START
    if "!choice!"=="2" goto :RunAsAdmin
    exit /b 1
)

echo.
echo ================================================
echo      Random File Relocation Tool %ADMIN_STATUS%
echo ================================================
echo.

:: Check if cache file exists and is recent (less than 24 hours old)
set "USE_CACHE=0"
if exist "%CACHE_FILE%" (
    echo Checking cache file...
    forfiles /p "%SCRIPT_DIR%" /m "dir_cache.tmp" /d -1 >nul 2>&1
    if !errorlevel! equ 0 (
        set "USE_CACHE=1"
        echo Using cached directory structure.
        echo.
    ) else (
        echo Cache file is outdated, rescanning...
        del "%CACHE_FILE%" >nul 2>&1
    )
)

if !USE_CACHE! equ 0 (
    echo Scanning directory structure...
    :: Get all subdirectories under current path
    dir /b /s /ad > "%CACHE_FILE%" 2>nul
)

:: Count total directories
set COUNT=0
for /f "delims=" %%i in (%CACHE_FILE%) do set /a COUNT+=1

if %COUNT%==0 (
    echo.
    powershell -Command "Write-Host 'ERROR: No accessible subdirectories found in the current path.' -ForegroundColor Red"
    echo.
    del "%CACHE_FILE%" >nul 2>&1
    echo [1] Try Again
    echo [2] Try With Admin
    echo [3] Exit
    echo.
    set /p choice="Select an option (1-3): "
    
    if "!choice!"=="1" goto :START
    if "!choice!"=="2" goto :RunAsAdmin
    exit /b 1
)

echo Found %COUNT% subdirectories.
echo.
echo Selecting random destination...
echo.

:: Create array to track tried directories
set "TRIED_DIRS="

:: Try up to 10 times to find a valid directory
set ATTEMPTS=0
set SUCCESS=0

:TryMove
set /a ATTEMPTS+=1
if %ATTEMPTS% gtr 10 (
    echo.
    powershell -Command "Write-Host 'ERROR: Unable to find a suitable directory after 10 attempts.' -ForegroundColor Red"
    echo.
    echo [1] Try Again
    echo [2] Try With Admin
    echo [3] Clear Cache and Try Again
    echo [4] Exit
    echo.
    set /p choice="Select an option (1-4): "
    
    if "!choice!"=="1" goto :START
    if "!choice!"=="2" goto :RunAsAdmin
    if "!choice!"=="3" (
        del "%CACHE_FILE%" >nul 2>&1
        goto :START
    )
    exit /b 1
)

:: Generate random number between 1 and COUNT
set /a "RANDOM_NUM=(!RANDOM! * 32768 + !RANDOM!) %% %COUNT% + 1"

:: Check if this number was already tried
echo !TRIED_DIRS! | find " %RANDOM_NUM% " >nul
if !errorlevel! equ 0 goto :TryMove

:: Add this number to tried list
set "TRIED_DIRS=!TRIED_DIRS! %RANDOM_NUM% "

:: Get the random directory path
set COUNTER=0
for /f "delims=" %%i in (%CACHE_FILE%) do (
    set /a COUNTER+=1
    if !COUNTER!==%RANDOM_NUM% set "TARGET_DIR=%%i"
)

echo Relocating file (Attempt %ATTEMPTS%/10)...

:: Test if we can write to the directory by attempting the move
move "%FILE_TO_MOVE%" "!TARGET_DIR!\" >nul 2>&1

if %ERRORLEVEL%==0 (
    set SUCCESS=1
    echo.
    powershell -Command "Write-Host 'File has been successfully moved to a random directory.' -ForegroundColor Green"
    echo.
    goto :EndSuccess
) else (
    echo Failed, trying different location...
    goto :TryMove
)

:EndSuccess
echo ================================================
echo.
pause
exit /b 0

:RunAsAdmin
echo.
echo Restarting with administrator privileges...
echo.

:: Get Windows version
for /f "tokens=4-5 delims=. " %%i in ('ver') do set VERSION=%%i.%%j

:: For Windows 7 (6.1) and 8.1 (6.3), use compatible method
if "%VERSION%"=="6.1" goto :Win7Admin
if "%VERSION%"=="6.3" goto :Win7Admin

:: For Windows 10/11, check for Windows Terminal
where wt.exe >nul 2>&1
if %ERRORLEVEL%==0 (
    powershell -Command "Start-Process wt.exe -ArgumentList 'cmd /k cd /d \"\"\"%SCRIPT_DIR%\"\"\" ^&^& \"\"\"%~f0\"\"\"' -Verb RunAs"
    timeout /t 1 /nobreak >nul
    exit
) else (
    powershell -Command "Start-Process cmd -ArgumentList '/k cd /d \"\"\"%SCRIPT_DIR%\"\"\" ^&^& \"\"\"%~f0\"\"\"' -Verb RunAs"
    timeout /t 1 /nobreak >nul
    exit
)

:Win7Admin
:: Windows 7/8.1 compatible elevation with proper directory preservation
powershell -Command "$dir='%SCRIPT_DIR%'; $script='%~f0'; Start-Process cmd -ArgumentList \"/k\",\"cd /d `\"$dir`\" & `\"$script`\"\" -Verb RunAs"
timeout /t 1 /nobreak >nul
exit