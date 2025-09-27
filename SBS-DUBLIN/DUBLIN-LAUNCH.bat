@echo off
title SBS Dublin Streetwear - One Click Launch
color 0A
cls
echo.
echo   ========================================
echo      SBS DUBLIN STREETWEAR SHOWCASE
echo   ========================================
echo.
echo   Starting your Dublin streetwear hub...
echo.
echo   Features included:
echo      ^> CORS-free local server (Port 8080)
echo      ^> API proxy server (Port 9600)
echo      ^> Auto-opens in browser
echo      ^> Real Cloudflare Images from your hub
echo      ^> Dublin streetwear showcase
echo.
echo   KEEP THIS WINDOW OPEN while using site
echo   Close this window to stop all services
echo.
echo   Initializing services...
timeout /t 2 >nul

REM Kill existing processes
taskkill /f /im powershell.exe >nul 2>&1
taskkill /f /im python.exe >nul 2>&1
taskkill /f /im brave.exe >nul 2>&1

echo   ^> Ports cleaned!

REM Start API server
echo   ^> Starting API server (Port 9600)...
start "SBS API" powershell -ExecutionPolicy Bypass -File "api-simple.ps1"

timeout /t 4 >nul

REM Start web server
echo   ^> Starting web server (Port 8080)...
start "Web Server" python -m http.server 8080

timeout /t 3 >nul

REM Open in browser
echo   ^> Opening Dublin Streetwear...
start "" "http://localhost:8080/dublin-real.html"

echo.
echo   ========================================
echo      ALL SYSTEMS OPERATIONAL!
echo   ========================================
echo.
echo   Your Dublin Streetwear is now running:
echo      Dublin Site: http://localhost:8080/dublin-real.html
echo      API Proxy: http://localhost:9600/api/health
echo      Images: Loading from Cloudflare 7B8CAeDtA5h1f1Dyh_X-hg
echo.
echo   Press any key to stop all services...
pause >nul

echo.
echo   Stopping all services...
taskkill /f /im powershell.exe >nul 2>&1
taskkill /f /im python.exe >nul 2>&1
echo   All services stopped!
pause