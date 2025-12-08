@echo off
REM Polyglot script: Works as both Windows batch and Unix shell
REM Windows: run-hook.cmd script-name [args...]
REM Unix: run-hook.cmd script-name [args...] (via bash)

REM Check for script name argument
if "%~1"=="" (
    echo Usage: run-hook.cmd script-name [args...]
    exit /b 1
)

REM Get the directory containing this script
set "HOOK_DIR=%~dp0"

REM Try to find Git Bash or WSL bash
where git >nul 2>&1
if %ERRORLEVEL% equ 0 (
    REM Use Git Bash
    for /f "tokens=*" %%i in ('where git') do set "GIT_PATH=%%~dpi"
    set "BASH_PATH=%GIT_PATH%..\bin\bash.exe"
    if exist "%BASH_PATH%" (
        "%BASH_PATH%" "%HOOK_DIR%%~1" %2 %3 %4 %5 %6 %7 %8 %9
        exit /b %ERRORLEVEL%
    )
)

REM Try WSL bash
where wsl >nul 2>&1
if %ERRORLEVEL% equ 0 (
    wsl bash "%HOOK_DIR%%~1" %2 %3 %4 %5 %6 %7 %8 %9
    exit /b %ERRORLEVEL%
)

REM Try bash directly (MSYS2, Cygwin, etc.)
where bash >nul 2>&1
if %ERRORLEVEL% equ 0 (
    bash "%HOOK_DIR%%~1" %2 %3 %4 %5 %6 %7 %8 %9
    exit /b %ERRORLEVEL%
)

echo Error: No bash interpreter found (Git Bash, WSL, or native bash required)
exit /b 1
