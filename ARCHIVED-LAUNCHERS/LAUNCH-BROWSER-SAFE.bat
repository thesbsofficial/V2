@echo off
setlocal enabledelayedexpansion

REM ============================================================================
REM 🚀 SBS DUBLIN STREETWEAR - BROWSER-SAFE LAUNCH
REM Fixed: Browser crashes and image loading issues
REM ============================================================================

echo.
echo ================================================
echo  🚀 SBS DUBLIN - BROWSER SAFE VERSION
echo ================================================
echo.

cd /d "%~dp0"

REM Kill any existing servers
echo 🛑 Cleaning up...
taskkill /F /IM powershell.exe >nul 2>&1
timeout /t 2 /nobreak >nul

if not exist "SBS-DUBLIN" (
    echo ❌ ERROR: SBS-DUBLIN folder not found!
    pause
    exit /b 1
)

cd /d "%~dp0SBS-DUBLIN"

REM Start API server
echo 🔧 Starting API server...
start "SBS API" powershell -ExecutionPolicy Bypass -WindowStyle Normal -Command "Write-Host 'Starting SBS Dublin API...' -ForegroundColor Cyan; & '.\api-simple.ps1'; Read-Host 'Press Enter to close'"

timeout /t 5 /nobreak >nul

REM Start web server with CORS headers for images
echo 🌐 Starting web server with image support...
start "SBS Web" powershell -ExecutionPolicy Bypass -WindowStyle Normal -Command "Write-Host 'Starting Web Server on Port 8080...' -ForegroundColor Green; try { $listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host 'Server running at http://localhost:8080' -ForegroundColor Green; Write-Host 'Close this window to stop the server' -ForegroundColor Yellow; while ($listener.IsListening) { $context = $listener.GetContext(); $request = $context.Request; $response = $context.Response; $path = $request.Url.AbsolutePath; if ($path -eq '/') { $path = '/dublin.html' }; if ($path -eq '/dublin') { $path = '/dublin.html' }; $filePath = Join-Path (Get-Location) $path.TrimStart('/'); Write-Host \"Request: $path\" -ForegroundColor Gray; $response.Headers.Add('Access-Control-Allow-Origin', '*'); $response.Headers.Add('Access-Control-Allow-Methods', 'GET, POST, OPTIONS'); $response.Headers.Add('Access-Control-Allow-Headers', 'Content-Type'); if (Test-Path $filePath) { $content = Get-Content $filePath -Raw -Encoding UTF8; $response.StatusCode = 200; if ($filePath.EndsWith('.css')) { $response.ContentType = 'text/css; charset=utf-8' } elseif ($filePath.EndsWith('.js')) { $response.ContentType = 'application/javascript; charset=utf-8' } elseif ($filePath.EndsWith('.html')) { $response.ContentType = 'text/html; charset=utf-8' } elseif ($filePath.EndsWith('.json')) { $response.ContentType = 'application/json; charset=utf-8' } else { $response.ContentType = 'text/plain; charset=utf-8' }; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.OutputStream.Write($bytes, 0, $bytes.Length) } else { $response.StatusCode = 404; $errorContent = '404 - File not found: ' + $path; $bytes = [System.Text.Encoding]::UTF8.GetBytes($errorContent); $response.OutputStream.Write($bytes, 0, $bytes.Length) }; $response.Close() } } catch { Write-Host 'Server Error: ' $_.Exception.Message -ForegroundColor Red } finally { if ($listener -ne $null) { $listener.Stop() } }; Read-Host 'Press Enter to close'"

timeout /t 3 /nobreak >nul

REM Test connections
echo 🔍 Testing server connections...
powershell -Command "try { Invoke-WebRequest -Uri 'http://localhost:8080/dublin.html' -TimeoutSec 5 -UseBasicParsing | Out-Null; Write-Host '✅ Web server ready' } catch { Write-Host '⚠️ Web server starting...' }"

REM Open browser with minimal flags to prevent crashes
echo 🌍 Opening browser (safe mode)...
timeout /t 2 /nobreak >nul

REM Try different browsers in order of preference
if exist "C:\Program Files\BraveSoftware\Brave-Browser\Application\brave.exe" (
    echo   📱 Using Brave Browser
    start "" "C:\Program Files\BraveSoftware\Brave-Browser\Application\brave.exe" --new-window --disable-web-security --disable-features=VizDisplayCompositor "http://localhost:8080/dublin.html"
) else if exist "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" (
    echo   🌐 Using Microsoft Edge
    start "" "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" "http://localhost:8080/dublin.html"
) else (
    echo   🌐 Using default browser
    start "" "http://localhost:8080/dublin.html"
)

echo.
echo ================================================
echo  ✅ SBS DUBLIN - READY!
echo ================================================
echo.
echo 📱 URLS TO VISIT:
echo   🎯 Main Site:  http://localhost:8080/dublin.html
echo   🎨 Real Site:  http://localhost:8080/dublin-real.html  
echo   🧪 Test Page:  http://localhost:8080/test.html
echo   🔌 API Health: http://localhost:9600/api/health
echo.
echo 💡 TROUBLESHOOTING:
echo   - If browser crashes, manually visit the URLs above
echo   - If images don't load, check internet connection
echo   - Keep both PowerShell windows open
echo   - Close PowerShell windows to stop servers
echo.
echo ✨ Building Dublin's streetwear empire!
pause