@echo off
echo.
echo ================================================
echo  🏪 SBS DUBLIN - SIMPLE WORKING LAUNCHER
echo ================================================
echo.

cd /d "%~dp0"
if not exist "SBS-DUBLIN" (
    echo ❌ ERROR: SBS-DUBLIN folder missing
    pause
    exit /b 1
)

echo 🧹 Cleaning up...
taskkill /F /IM powershell.exe >nul 2>&1

cd /d "%~dp0SBS-DUBLIN"

echo 🔧 Starting API...
start "API" cmd /c "powershell -ExecutionPolicy Bypass -File api-simple.ps1 && pause"

timeout /t 5 /nobreak >nul

echo 🌐 Starting web server...
start "Web" powershell -ExecutionPolicy Bypass -NoExit -Command "Write-Host 'Starting Web Server on Port 8080...' -ForegroundColor Cyan; $listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host 'Server running at http://localhost:8080' -ForegroundColor Green; Write-Host 'Close this window to stop server' -ForegroundColor Yellow; while ($listener.IsListening) { try { $context = $listener.GetContext(); $response = $context.Response; $request = $context.Request; $path = $request.Url.AbsolutePath; Write-Host \"Request: $path\" -ForegroundColor Gray; if ($path -eq '/' -or $path -eq '/dublin') { $path = '/dublin-media-hub-style.html' }; $filePath = Join-Path (Get-Location) $path.TrimStart('/'); if (Test-Path $filePath) { $content = Get-Content $filePath -Raw -Encoding UTF8; $response.StatusCode = 200; if ($filePath.EndsWith('.css')) { $response.ContentType = 'text/css' } elseif ($filePath.EndsWith('.js')) { $response.ContentType = 'application/javascript' } elseif ($filePath.EndsWith('.html')) { $response.ContentType = 'text/html' } else { $response.ContentType = 'text/plain' }; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $bytes.Length; $response.OutputStream.Write($bytes, 0, $bytes.Length) } else { $response.StatusCode = 404; $content = 'File not found: ' + $path; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $bytes.Length; $response.OutputStream.Write($bytes, 0, $bytes.Length) }; $response.Close() } catch { Write-Host \"Server error: $($_.Exception.Message)\" -ForegroundColor Red } }"

timeout /t 3 /nobreak >nul

echo 🌍 Opening browser...
start "" "http://localhost:8080/dublin-media-hub-style.html"

echo.
echo ================================================
echo  ✅ DUBLIN READY!
echo ================================================
echo.
echo 📍 URLs:
echo   Enhanced: http://localhost:8080/dublin-media-hub-style.html
echo   Original: http://localhost:8080/dublin.html
echo   API Test: http://localhost:9600/api/health
echo.
echo 🛑 Close both command windows to stop
echo.
pause
