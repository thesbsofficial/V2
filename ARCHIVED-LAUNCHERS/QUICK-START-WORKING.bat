@echo off
setlocal enabledelayedexpansion

echo.
echo ================================================
echo  🚀 SBS DUBLIN - SIMPLE QUICK START (FIXED)
echo ================================================
echo.

cd /d "%~dp0"

REM Kill existing processes
echo 🛑 Cleaning up existing processes...
taskkill /F /IM powershell.exe /T >nul 2>&1
taskkill /F /IM python.exe >nul 2>&1

if not exist "SBS-DUBLIN" (
    echo ❌ ERROR: SBS-DUBLIN folder missing!
    pause
    exit /b 1
)

cd /d "%~dp0SBS-DUBLIN"

echo 🔧 Starting SBS API...
start "SBS API" powershell -ExecutionPolicy Bypass -NoExit -Command "& '.\api-simple.ps1'"

timeout /t 5 /nobreak >nul

echo 🌐 Starting web server...

REM PowerShell web server (since Python not installed)
start "Web Server" powershell -ExecutionPolicy Bypass -NoExit -Command "$listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host 'Web server at http://localhost:8080' -ForegroundColor Green; while($listener.IsListening) { $context = $listener.GetContext(); $response = $context.Response; $path = $context.Request.Url.AbsolutePath; if($path -eq '/') { $path = '/dublin.html' }; if($path -eq '/dublin') { $path = '/dublin.html' }; $filePath = Join-Path (Get-Location) $path.TrimStart('/'); if(Test-Path $filePath) { $content = Get-Content $filePath -Raw; if($filePath.EndsWith('.css')) { $response.ContentType = 'text/css' }; if($filePath.EndsWith('.js')) { $response.ContentType = 'application/javascript' }; if($filePath.EndsWith('.html')) { $response.ContentType = 'text/html' }; $response.StatusCode = 200; $bytes = [Text.Encoding]::UTF8.GetBytes($content); $response.OutputStream.Write($bytes,0,$bytes.Length) } else { $response.StatusCode = 404; $bytes = [Text.Encoding]::UTF8.GetBytes('File not found'); $response.OutputStream.Write($bytes,0,$bytes.Length) }; $response.Close() }"

timeout /t 3 /nobreak >nul

echo 🌍 Opening site...
start "" "http://localhost:8080/dublin.html"

echo.
echo ================================================
echo  ✅ SBS DUBLIN READY!
echo ================================================
echo.
echo 📍 URLs:
echo   Main: http://localhost:8080/dublin.html
echo   Test: http://localhost:8080/test.html  
echo   API:  http://localhost:9600/api/health
echo.
echo 🛑 Close both PowerShell windows to stop
echo 💡 If browser doesn't open, manually visit the URLs above
pause