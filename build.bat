@echo off
REM ============================================================
REM Hummingbird+ SpinalHDL Build Script
REM ============================================================

cd /d "%~dp0"

echo.
echo ============================================================
echo Hummingbird+ SpinalHDL Build
echo ============================================================
echo.

REM Check if sbt exists locally or in PATH
set SBT_DIR=%~dp0sbt\sbt\bin
if exist "%SBT_DIR%\sbt.bat" (
    set SBT=%SBT_DIR%\sbt.bat
) else (
    where sbt >nul 2>&1
    if %ERRORLEVEL% neq 0 (
        echo ERROR: sbt not found
        echo Please run: powershell -Command "Invoke-WebRequest -Uri 'https://github.com/sbt/sbt/releases/download/v1.9.7/sbt-1.9.7.zip' -OutFile 'sbt.zip'"
        echo Then extract and run this script again
        exit /b 1
    ) else (
        set SBT=sbt
    )
)

REM Compile the project
echo [1/3] Compiling SpinalHDL sources...
call "%SBT%" compile
if %ERRORLEVEL% neq 0 (
    echo ERROR: Compilation failed
    exit /b 1
)

echo.
echo [2/3] Generating Verilog...
call "%SBT%" "runMain top.Qwen3Inst"
if %ERRORLEVEL% neq 0 (
    echo ERROR: Verilog generation failed
    exit /b 1
)

echo.
echo [3/3] Done!
echo.
echo Generated Verilog files:
dir /b *.v 2>nul
echo.
echo Next steps:
echo   1. Create Vivado project (see scripts/create_vivado_project.tcl)
echo   2. Import generated Verilog files
echo   3. Run synthesis targeting XCZU3EG
echo.