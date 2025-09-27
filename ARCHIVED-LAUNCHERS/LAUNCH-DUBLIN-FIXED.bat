@echo off
title SBS Dublin Streetwear - Fixed Launcher
color 0A
cls

echo.
echo ================================================
echo  🏪 SBS DUBLIN STREETWEAR - FIXED LAUNCHER  
echo ================================================
echo.

cd /d "%~dp0"

REM Verify SBS-DUBLIN exists
if not exist "SBS-DUBLIN" (
    echo ❌ ERROR: SBS-DUBLIN folder not found!
    pause
    exit /b 1
)

echo 🧹 Cleaning up any existing processes...
taskkill /F /IM powershell.exe >nul 2>&1
timeout /t 2 >nul

cd /d "%~dp0SBS-DUBLIN"

echo 🔧 Starting SBS Dublin API...
start "SBS Dublin API" powershell -ExecutionPolicy Bypass -NoExit -Command "Write-Host 'SBS Dublin API Starting...' -ForegroundColor Green; try { & '.\api-simple.ps1' } catch { Write-Host 'API Error: ' $_.Exception.Message -ForegroundColor Red; Read-Host 'Press Enter to close' }"

echo ⏳ Waiting for API to start...
timeout /t 5 >nul

echo 🌐 Starting web server...
start "SBS Dublin Web" powershell -ExecutionPolicy Bypass -NoExit -Command "Write-Host 'Starting Web Server on Port 8080...' -ForegroundColor Cyan; $listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host 'Web server running at http://localhost:8080' -ForegroundColor Green; Write-Host 'Available pages:' -ForegroundColor Yellow; Write-Host '  - http://localhost:8080/dublin.html (Original)' -ForegroundColor White; Write-Host '  - http://localhost:8080/dublin-media-hub-style.html (Enhanced)' -ForegroundColor White; Write-Host '  - http://localhost:8080/dublin-real.html (Alternative)' -ForegroundColor White; Write-Host 'Close this window to stop the server' -ForegroundColor Yellow; while (`$listener.IsListening) { `$context = `$listener.GetContext(); `$request = `$context.Request; `$response = `$context.Response; `$path = `$request.Url.AbsolutePath; if (`$path -eq '/') { `$path = '/dublin-media-hub-style.html' }; if (`$path -eq '/dublin') { `$path = '/dublin-media-hub-style.html' }; `$filePath = Join-Path (Get-Location) `$path.TrimStart('/'); Write-Host `"Request: `$path`" -ForegroundColor Gray; `$response.Headers.Add('Access-Control-Allow-Origin', '*'); `$response.Headers.Add('Access-Control-Allow-Methods', 'GET, POST, OPTIONS'); `$response.Headers.Add('Access-Control-Allow-Headers', 'Content-Type'); if (Test-Path `$filePath) { `$content = Get-Content `$filePath -Raw -Encoding UTF8; `$response.StatusCode = 200; if (`$filePath.EndsWith('.css')) { `$response.ContentType = 'text/css; charset=utf-8' } elseif (`$filePath.EndsWith('.js')) { `$response.ContentType = 'application/javascript; charset=utf-8' } elseif (`$filePath.EndsWith('.html')) { `$response.ContentType = 'text/html; charset=utf-8' } else { `$response.ContentType = 'text/plain; charset=utf-8' }; `$bytes = [System.Text.Encoding]::UTF8.GetBytes(`$content); `$response.OutputStream.Write(`$bytes, 0, `$bytes.Length) } else { `$response.StatusCode = 404; `$errorContent = '404 - File not found: ' + `$path; `$bytes = [System.Text.Encoding]::UTF8.GetBytes(`$errorContent); `$response.OutputStream.Write(`$bytes, 0, `$bytes.Length) }; `$response.Close() }; Write-Host 'Server stopped' -ForegroundColor Red"

echo ⏳ Waiting for web server to start...
timeout /t 3 >nul

echo 🌍 Opening Dublin showcase...
start "" "http://localhost:8080/dublin-media-hub-style.html"

echo.
echo ================================================
echo  ✅ SBS DUBLIN READY!
echo ================================================
echo.
echo 📍 Available URLs:
echo   🎯 Enhanced:   http://localhost:8080/dublin-media-hub-style.html
echo   🎨 Original:   http://localhost:8080/dublin.html
echo   🧪 Real:       http://localhost:8080/dublin-real.html
echo   🔌 API Health: http://localhost:9600/api/health
echo.
echo 💡 TIPS:
echo   - Images use SVG placeholders (no internet required)
echo   - Press 'D' in browser for debug info
echo   - Use arrow keys to navigate carousel
echo   - Keep both PowerShell windows open
echo.
echo ✨ Building Dublin's streetwear empire!
pause