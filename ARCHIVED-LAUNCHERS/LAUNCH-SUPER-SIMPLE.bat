@echo off
echo.
echo ================================================
echo  🏪 SBS DUBLIN - SUPER SIMPLE LAUNCHER
echo ================================================
echo.

REM Kill any existing processes
taskkill /F /IM powershell.exe >nul 2>&1
timeout /t 2 /nobreak >nul

cd /d "%~dp0SBS-DUBLIN"

REM Start API server
echo 🔧 Starting API server...
start "SBS API" powershell -ExecutionPolicy Bypass -NoExit -Command "Write-Host 'Starting SBS API...' -ForegroundColor Green; try { & './api-simple.ps1' } catch { Write-Host 'Error:' $_.Exception.Message -ForegroundColor Red }; Write-Host 'API Ready. Keep this window open.' -ForegroundColor Yellow"

timeout /t 3 /nobreak >nul

REM Start simple web server using Python if available, otherwise PowerShell
echo 🌐 Starting web server...
python --version >nul 2>&1
if !errorlevel! == 0 (
    echo   Using Python web server
    start "SBS Web" cmd /c "python -m http.server 8080"
) else (
    echo   Using PowerShell web server
    start "SBS Web" powershell -ExecutionPolicy Bypass -NoExit -Command "Write-Host 'Starting PowerShell Web Server...' -ForegroundColor Cyan; $listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host 'Web server running at http://localhost:8080' -ForegroundColor Green; Write-Host 'Close this window to stop' -ForegroundColor Yellow; while ($listener.IsListening) { try { $context = $listener.GetContext(); $response = $context.Response; $request = $context.Request; $path = $request.Url.AbsolutePath; Write-Host \"Request: $path\" -ForegroundColor Gray; if ($path -eq '/' -or $path -eq '/dublin') { $path = '/dublin-media-hub-style.html' }; $filePath = Join-Path (Get-Location) $path.TrimStart('/'); if (Test-Path $filePath) { $content = Get-Content $filePath -Raw -Encoding UTF8; $response.StatusCode = 200; if ($filePath.EndsWith('.css')) { $response.ContentType = 'text/css; charset=utf-8' } elseif ($filePath.EndsWith('.js')) { $response.ContentType = 'application/javascript; charset=utf-8' } elseif ($filePath.EndsWith('.html')) { $response.ContentType = 'text/html; charset=utf-8' } else { $response.ContentType = 'text/plain; charset=utf-8' }; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $bytes.Length; $response.OutputStream.Write($bytes, 0, $bytes.Length) } else { $response.StatusCode = 404; $content = '404 - File not found: ' + $path; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $bytes.Length; $response.OutputStream.Write($bytes, 0, $bytes.Length) }; $response.Close() } catch { Write-Host 'Server error:' $_.Exception.Message -ForegroundColor Red } }"
)

timeout /t 5 /nobreak >nul

REM Test if server is responding
echo 🔍 Testing server...
powershell -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:8080/' -TimeoutSec 5 -UseBasicParsing; Write-Host '✅ Server is responding' -ForegroundColor Green } catch { Write-Host '❌ Server not responding:' $_.Exception.Message -ForegroundColor Red }"

echo 🌍 Opening browser...
start "" "http://localhost:8080/dublin-media-hub-style.html"

echo.
echo ================================================
echo  ✅ SBS DUBLIN LAUNCHED!
echo ================================================
echo.
echo 📍 Your URLs:
echo   Main: http://localhost:8080/dublin-media-hub-style.html
echo   Alt:  http://localhost:8080/dublin.html
echo   Test: http://localhost:8080/test.html
echo   API:  http://localhost:9600/api/health
echo.
echo 💡 TROUBLESHOOTING:
echo   1. Keep both windows open (API and Web)
echo   2. If browser shows "can't connect", wait 10 seconds and refresh
echo   3. Check both PowerShell windows for errors
echo   4. Try the URLs manually if auto-open fails
echo.
pause