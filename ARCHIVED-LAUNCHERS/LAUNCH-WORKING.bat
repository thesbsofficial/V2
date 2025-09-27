@echo off
setlocal enabledelayedexpansion

REM ============================================================================
REM 🚀 SBS DUBLIN STREETWEAR - WORKING LAUNCH (FIXED)
REM This version fixes all the issues with the original launchers
REM ============================================================================

echo.
echo ================================================
echo  🚀 SBS DUBLIN STREETWEAR - STARTING...
echo ================================================
echo.

REM Change to the script directory
cd /d "%~dp0"

REM Check if SBS-DUBLIN folder exists
if not exist "SBS-DUBLIN" (
    echo ❌ ERROR: SBS-DUBLIN folder not found!
    echo    Expected location: %~dp0SBS-DUBLIN
    pause
    exit /b 1
)

REM Kill any existing servers first (ignore errors)
echo 🛑 Stopping any running services...
taskkill /F /IM powershell.exe >nul 2>&1
taskkill /F /IM python.exe >nul 2>&1

REM Start the API server
echo 🔧 Starting SBS Dublin API...
cd /d "%~dp0SBS-DUBLIN"

REM Check if api.ps1 exists
if not exist "api.ps1" (
    echo ❌ ERROR: api.ps1 not found in SBS-DUBLIN folder!
    pause
    exit /b 1
)

REM Start API in new window
start "SBS API Server" powershell -ExecutionPolicy Bypass -NoExit -Command "& '.\api.ps1'"

echo   ⏳ Waiting for API to initialize...
timeout /t 8 /nobreak >nul

REM Start web server (PowerShell-based since Python not available)
echo 🌐 Starting web server (PowerShell)...

REM Start web server in new window with better error handling
start "SBS Web Server" powershell -ExecutionPolicy Bypass -NoExit -Command "try { $listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host 'Web server running at http://localhost:8080' -ForegroundColor Green; Write-Host 'Press Ctrl+C to stop' -ForegroundColor Yellow; while ($listener.IsListening) { $context = $listener.GetContext(); $request = $context.Request; $response = $context.Response; $path = $request.Url.AbsolutePath; if ($path -eq '/') { $path = '/dublin.html' }; if ($path -eq '/dublin') { $path = '/dublin.html' }; $filePath = Join-Path (Get-Location) $path.TrimStart('/'); if (Test-Path $filePath) { $content = Get-Content $filePath -Raw -Encoding UTF8; $response.StatusCode = 200; if ($filePath.EndsWith('.css')) { $response.ContentType = 'text/css; charset=utf-8' } elseif ($filePath.EndsWith('.js')) { $response.ContentType = 'application/javascript; charset=utf-8' } elseif ($filePath.EndsWith('.html')) { $response.ContentType = 'text/html; charset=utf-8' } else { $response.ContentType = 'text/plain; charset=utf-8' }; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.OutputStream.Write($bytes, 0, $bytes.Length) } else { $response.StatusCode = 404; $errorContent = 'File not found: ' + $path; $bytes = [System.Text.Encoding]::UTF8.GetBytes($errorContent); $response.OutputStream.Write($bytes, 0, $bytes.Length) }; $response.Close() } } catch { Write-Host 'Error: ' $_.Exception.Message -ForegroundColor Red; Read-Host 'Press Enter to exit' }"

echo   ⏳ Waiting for web server to start...
timeout /t 5 /nobreak >nul

REM Test if services are responding
echo 🔍 Testing services...
powershell -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:8080/dublin.html' -TimeoutSec 3 -UseBasicParsing; Write-Host '✅ Web server responding' } catch { Write-Host '⚠️  Web server not responding yet' }"

powershell -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:9600/api/health' -TimeoutSec 3 -UseBasicParsing; Write-Host '✅ API server responding' } catch { Write-Host '⚠️  API server not responding yet' }"

REM Open browser
echo 🌍 Opening Dublin streetwear showcase...
timeout /t 2 /nobreak >nul
start "" "http://localhost:8080/dublin.html"

echo.
echo ================================================
echo  ✅ SBS DUBLIN STREETWEAR - LAUNCHED!
echo ================================================
echo.
echo 📊 Your URLs:
echo   🎯 Main Site:  http://localhost:8080/dublin.html
echo   🎯 Alt Site:   http://localhost:8080/dublin-real.html
echo   🔌 API Health: http://localhost:9600/api/health  
echo   🧪 Test Page:  http://localhost:8080/test.html
echo.
echo 💡 IMPORTANT:
echo   - Keep both PowerShell windows open
echo   - Close them to stop the servers
echo   - If browser doesn't open, manually go to the URLs above
echo.
echo ✨ Building Dublin's streetwear empire!
echo.
pause