@echo off
title SBS Dublin Streetwear - Unified Launcher (Media Hub Style)
color 0A
cls
echo.
echo  ████████╗ ███████╗ ██████╗  ███████╗
echo  ██╔════╝ ██╔════╝ ██╔══██╗ ██╔════╝
echo  ███████╗ ███████╗ ██████╔╝ ███████╗
echo  ╚════██║ ╚════██║ ██╔══██╗ ╚════██║
echo  ████████║ ███████║ ██████╔╝ ███████║
echo  ╚═══════╝ ╚══════╝ ╚═════╝  ╚══════╝
echo.
echo  🏪 SBS DUBLIN STREETWEAR - UNIFIED LAUNCHER
echo  ═══════════════════════════════════════════
echo.
echo  🚀 Features included:
echo     • CORS-free local server (Port 8080)
echo     • Auto-opens in Brave browser with optimal settings
echo     • Dublin streetwear showcase
echo     • SBS API integration (Port 9600)
echo     • Lead capture system
echo.
echo  ⚠️  KEEP THIS WINDOW OPEN while using Dublin Showcase
echo  🛑 Close this window to stop all services
echo.
echo  📡 Initializing services...
timeout /t 2 >nul

REM Change to script directory
cd /d "%~dp0"

if not exist "SBS-DUBLIN" (
    echo  ❌ ERROR: SBS-DUBLIN folder not found!
    echo     Expected: %~dp0SBS-DUBLIN
    pause
    exit /b 1
)

REM Clean up any existing processes (Media Hub style)
echo  🧹 Cleaning up ports...
netsh http delete urlreservation url=http://localhost:8080/ >nul 2>&1
netsh http delete urlreservation url=http://localhost:9600/ >nul 2>&1
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8080 "') do (
    taskkill /PID %%a /F >nul 2>&1
)
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":9600 "') do (
    taskkill /PID %%a /F >nul 2>&1
)

REM Change to SBS-DUBLIN directory
cd /d "%~dp0SBS-DUBLIN"

REM Start the API server in background (Media Hub style)
echo  🔧 Starting SBS Dublin API (Port 9600)...
start /B powershell.exe -ExecutionPolicy Bypass -File "api-simple.ps1" -Port 9600

REM Wait a moment for API server to initialize
timeout /t 3 >nul

REM Start main web server with browser auto-open (Media Hub style)
echo  📡 Starting Dublin web server (Port 8080)...
echo  🌐 Opening Dublin Streetwear in Brave browser...
echo.
echo  ✅ All systems operational!
echo     • Dublin Showcase: http://localhost:8080/dublin.html
echo     • Alternative View: http://localhost:8080/dublin-real.html
echo     • API Health: http://localhost:9600/api/health
echo     • Test Page: http://localhost:8080/test.html
echo.

powershell -Command "Add-Type -AssemblyName System.Web; $listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host ' 🟢 DUBLIN SERVER RUNNING on localhost:8080' -ForegroundColor Green; Write-Host ' 🔧 API Server active on localhost:9600' -ForegroundColor Cyan; Write-Host ' 🚀 Opening Dublin Streetwear Showcase...' -ForegroundColor Yellow; try { Start-Process 'C:\Program Files\BraveSoftware\Brave-Browser\Application\brave.exe' -ArgumentList '--disable-web-security --disable-features=VizDisplayCompositor --user-data-dir=C:\temp\brave-dublin-sbs --new-window http://localhost:8080/dublin.html' } catch { try { Start-Process 'msedge.exe' -ArgumentList 'http://localhost:8080/dublin.html' } catch { Start-Process 'http://localhost:8080/dublin.html' } }; while ($listener.IsListening) { $context = $listener.GetContext(); $response = $context.Response; $request = $context.Request; $path = $request.Url.LocalPath.TrimStart('/'); if ($path -eq '' -or $path -eq 'dublin') { $path = 'dublin.html' }; $fullPath = Join-Path (Get-Location) $path; if (Test-Path $fullPath) { $content = Get-Content $fullPath -Raw -Encoding UTF8; $response.Headers.Add('Access-Control-Allow-Origin', '*'); $response.Headers.Add('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS'); $response.Headers.Add('Access-Control-Allow-Headers', '*'); $response.Headers.Add('Cache-Control', 'no-cache'); $response.ContentType = if ($path -like '*.html') { 'text/html; charset=utf-8' } elseif ($path -like '*.js') { 'application/javascript; charset=utf-8' } elseif ($path -like '*.css') { 'text/css; charset=utf-8' } elseif ($path -like '*.json') { 'application/json; charset=utf-8' } else { 'text/plain; charset=utf-8' }; $buffer = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $buffer.Length; $response.OutputStream.Write($buffer, 0, $buffer.Length); } else { $response.StatusCode = 404; $error404 = '<!DOCTYPE html><html><head><title>404 - Not Found</title><style>body{background:#000;color:#00ff41;font-family:monospace;padding:50px;text-align:center}</style></head><body><h1>404 - File Not Found</h1><p>Path: /' + $path + '</p><p><a href=""/dublin.html"" style=""color:#D4AF37"">Go to Dublin Showcase</a></p></body></html>'; $buffer = [System.Text.Encoding]::UTF8.GetBytes($error404); $response.ContentLength64 = $buffer.Length; $response.OutputStream.Write($buffer, 0, $buffer.Length); }; $response.Close(); }"

echo.
echo  🛑 All services stopped.
echo  📝 Thank you for using SBS Dublin Streetwear!
echo.
pause