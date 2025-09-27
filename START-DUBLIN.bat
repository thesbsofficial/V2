@echo off
echo ================================================
echo  🚀 STARTING SBS DUBLIN BUSINESS SYSTEM
echo ================================================
echo.
echo Starting Dublin Lead API Server...
start "Dublin API" powershell -NoExit -Command "& '.\api-dublin-leads.ps1'"

timeout /t 3 /nobreak >nul

echo Opening Dublin Showcase...
start "" "dublin.html"

echo.
echo ✅ Dublin System Ready!
echo 📊 API Server: http://localhost:9600
echo 🏪 Showcase: dublin.html
echo.
pause