@echo off
echo.
echo ================================================
echo  🔍 SBS DUBLIN DIAGNOSTIC TOOL
echo ================================================
echo.

cd /d "%~dp0"

echo 📁 CHECKING FILE STRUCTURE:
if exist "SBS-DUBLIN" (
    echo ✅ SBS-DUBLIN folder exists
    if exist "SBS-DUBLIN\api.ps1" (
        echo ✅ api.ps1 exists
    ) else (
        echo ❌ api.ps1 missing
    )
    if exist "SBS-DUBLIN\api-simple.ps1" (
        echo ✅ api-simple.ps1 exists  
    ) else (
        echo ❌ api-simple.ps1 missing
    )
    if exist "SBS-DUBLIN\dublin.html" (
        echo ✅ dublin.html exists
    ) else (
        echo ❌ dublin.html missing
    )
) else (
    echo ❌ SBS-DUBLIN folder missing
)

echo.
echo 🔧 CHECKING SYSTEM REQUIREMENTS:

REM Check PowerShell
powershell -Command "Write-Host '✅ PowerShell available: ' $PSVersionTable.PSVersion" 2>nul || echo ❌ PowerShell not working

REM Check Python
python --version >nul 2>&1
if !errorlevel! == 0 (
    python --version 2>&1 | findstr /C:"Python" && echo ✅ Python available
) else (
    echo ⚠️  Python not available (using PowerShell server instead)
)

echo.
echo 🌐 CHECKING PORTS:
netstat -an | findstr ":8080" >nul && echo ⚠️  Port 8080 in use || echo ✅ Port 8080 available
netstat -an | findstr ":9600" >nul && echo ⚠️  Port 9600 in use || echo ✅ Port 9600 available

echo.
echo 📋 PROCESS CHECK:
tasklist | findstr "powershell.exe" >nul && echo ⚠️  PowerShell processes running || echo ✅ No conflicting PowerShell processes
tasklist | findstr "python.exe" >nul && echo ⚠️  Python processes running || echo ✅ No conflicting Python processes

echo.
echo 🔐 EXECUTION POLICY:
powershell -Command "Write-Host 'PowerShell Execution Policy:' (Get-ExecutionPolicy)"

echo.
echo 💡 RECOMMENDATIONS:
echo   - If ports are in use, close other applications
echo   - If PowerShell processes running, restart your computer
echo   - Use LAUNCH-WORKING.bat or QUICK-START-WORKING.bat
echo.
pause