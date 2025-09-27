@echo off
REM ============================================================================
REM 🚀 SBS DUBLIN STREETWEAR - SIMPLE LAUNCH
REM Just double-click this file and everything starts!
REM ============================================================================

echo.
echo ================================================
echo  🚀 SBS DUBLIN STREETWEAR - STARTING...
echo ================================================
echo.

REM Kill any existing servers first
taskkill /F /IM powershell.exe >nul 2>&1
taskkill /F /IM python.exe >nul 2>&1

echo 🔧 Starting SBS Dublin API...
start "SBS API" cmd /c "cd /d "%~dp0SBS-DUBLIN" && powershell -ExecutionPolicy Bypass -File "api.ps1" && pause"

echo   ⏳ Waiting for API to start...
timeout /t 8 /nobreak >nul

echo 🌐 Starting web server...
cd /d "%~dp0SBS-DUBLIN"

python --version >nul 2>&1
if !errorlevel! == 0 (
    start "Dublin Web" cmd /c "python -m http.server 8080 && pause"
) else (
    start "Dublin Web" cmd /c "powershell -Command "$l=New-Object System.Net.HttpListener;$l.Prefixes.Add('http://localhost:8080/');$l.Start();Write-Host 'Web server running at http://localhost:8080';while($l.IsListening){$c=$l.GetContext();$r=$c.Response;$p=$c.Request.Url.AbsolutePath;if($p -eq '/'){$p='/dublin.html'};if($p -eq '/dublin'){$p='/dublin.html'};$f=Join-Path (Get-Location) $p.TrimStart('/');if(Test-Path $f){$content=Get-Content $f -Raw;$r.StatusCode=200;if($f.EndsWith('.css')){$r.ContentType='text/css'};if($f.EndsWith('.js')){$r.ContentType='application/javascript'};$bytes=[Text.Encoding]::UTF8.GetBytes($content);$r.OutputStream.Write($bytes,0,$bytes.Length)}else{$r.StatusCode=404;$bytes=[Text.Encoding]::UTF8.GetBytes('File not found');$r.OutputStream.Write($bytes,0,$bytes.Length)};$r.Close()};Write-Host 'Server stopped'" && pause"
)

echo   ⏳ Waiting for web server...
timeout /t 5 /nobreak >nul

echo 🌍 Opening Dublin streetwear showcase...
start "" "http://localhost:8080/dublin"

echo.
echo ================================================
echo  ✅ SBS DUBLIN STREETWEAR - READY!
echo ================================================
echo.
echo 📊 Your URLs:
echo   🎯 Main Site:  http://localhost:8080/dublin
echo   🔌 API:        http://localhost:9600/api/health
echo   🧪 Test Page:  http://localhost:8080/test.html
echo.
echo 🛑 To stop: Close both command windows
echo.
echo ✨ Building Dublin's streetwear empire!
echo.
pause