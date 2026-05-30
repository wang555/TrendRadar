@echo off
:: 使用系统默认编码而不是强制 UTF-8
setlocal enabledelayedexpansion

echo ==========================================
echo   TrendRadar MCP Setup (Windows)
echo ==========================================
echo:

REM Get current directory
set "PROJECT_ROOT=%CD%"
echo Project Directory: %PROJECT_ROOT%
echo:

REM Check Python
echo Checking Python...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not detected. Please install Python 3.10+
    echo Download: https://www.python.org/downloads/
    pause
    exit /b 1
)
for /f "tokens=2" %%v in ('python --version 2^>^&1') do set "PY_VER=%%v"
for /f "tokens=1,2 delims=." %%a in ("%PY_VER%") do (
    if %%a lss 3 (
        echo [ERROR] Python %%a.%%b detected, but Python 3.10+ is required.
        echo Download: https://www.python.org/downloads/
        pause
        exit /b 1
    )
    if %%a equ 3 if %%b lss 10 (
        echo [ERROR] Python %%a.%%b detected, but Python 3.10+ is required.
        echo Download: https://www.python.org/downloads/
        pause
        exit /b 1
    )
)
echo Python %PY_VER% OK
echo:

REM Check UV
echo Checking UV...
where uv >nul 2>&1
if %errorlevel% neq 0 (
    echo [1/3] UV not installed, installing automatically...
    echo:
    
    REM Use Bypass execution policy
    powershell -ExecutionPolicy Bypass -Command "irm https://astral.sh/uv/install.ps1 | iex"
    
    REM Verify UV installation by checking if uv is now available
    set "UV_FOUND=0"
    where uv >nul 2>&1 && set "UV_FOUND=1"
    if "!UV_FOUND!"=="0" (
        REM Also check common install location
        if exist "%USERPROFILE%\.local\bin\uv.exe" (
            set "UV_FOUND=1"
        )
    )
    if "!UV_FOUND!"=="0" (
        echo [ERROR] UV installation failed or UV is not on PATH
        echo:
        echo Please install UV manually:
        echo   Method 1: Visit https://docs.astral.sh/uv/getting-started/installation/
        echo   Method 2: Use pip install uv
        pause
        exit /b 1
    )
    
    echo:
    echo [SUCCESS] UV installed successfully
    echo [IMPORTANT] Please follow these steps:
    echo   1. Close this window
    echo   2. Reopen Command Prompt or PowerShell
    echo   3. Navigate to project directory: cd "%PROJECT_ROOT%"
    echo   4. Run this script again: setup-windows-en.bat
    echo:
    pause
    exit /b 0
) else (
    echo [1/3] UV already installed
    uv --version
)
echo:

REM Check pyproject.toml exists before installing
if not exist "pyproject.toml" (
    echo [ERROR] pyproject.toml not found in %PROJECT_ROOT%
    echo Please make sure you are running this script from the TrendRadar project root.
    pause
    exit /b 1
)

echo [2/3] Installing project dependencies...
echo:

REM Install dependencies with UV
uv sync
if %errorlevel% neq 0 (
    echo [ERROR] Dependency installation failed
    echo:
    echo Possible causes:
    echo   - Missing pyproject.toml file
    echo   - Network connection issues
    echo   - Incompatible Python version
    pause
    exit /b 1
)
echo:

echo [3/3] Checking configuration file...
if not exist "config\config.yaml" (
    echo [WARNING] Configuration file not found: config\config.yaml
    echo Please create config\config.yaml before running the MCP server.
    echo Refer to the project documentation for the required configuration format.
    echo:
)

REM Get UV path
for /f "tokens=*" %%i in ('where uv 2^>nul') do set "UV_PATH=%%i"
if not defined UV_PATH (
    echo [WARNING] Unable to get UV path, please find it manually
    set "UV_PATH=uv"
)

echo:
echo ==========================================
echo   Setup Complete!
echo ==========================================
echo:
echo MCP Server Configuration:
echo:
echo   Command: %UV_PATH%
echo   Working Directory: %PROJECT_ROOT%
echo:
echo   Arguments (one per line):
echo     --directory
echo     %PROJECT_ROOT%
echo     run
echo     python
echo     -m
echo     mcp_server.server
echo:
echo Documentation: README-Cherry-Studio.md
echo:
pause
