@echo off
echo.
echo ================================================
echo  🚀 SBS DUBLIN - QUICK START
echo ================================================
echo.

REM Kill existing processes
taskkill /F /IM powershell.exe /T >nul 2>&1
taskkill /F /IM python.exe >nul 2>&1

echo 🔧 Starting SBS API...
start "SBS API" powershell -ExecutionPolicy Bypass -File "%~dp0SBS-DUBLIN\api-simple.ps1"

timeout /t 5 /nobreak

echo 🌐 Starting web server...
cd /d "%~dp0SBS-DUBLIN"

python --version >nul 2>&1
if !errorlevel! == 0 (
    echo   📍 Using Python server
    start "Web Server" python -m http.server 8080
) else (
    echo   📍 Using basic PowerShell server  
    start "Web Server" powershell -ExecutionPolicy Bypass -Command "$l=[System.Net.HttpListener]::new();$l.Prefixes.Add('http://localhost:8080/');$l.Start();Write-Host 'Web server at http://localhost:8080';while($l.IsListening){$c=$l.GetContext();$r=$c.Response;$p=$c.Request.Url.AbsolutePath;if($p -eq '/'){$p='/dublin.html'};$f=Join-Path (Get-Location) $p.TrimStart('/');if(Test-Path $f){$content=Get-Content $f -Raw;if($f.EndsWith('.css')){$r.ContentType='text/css'};if($f.EndsWith('.js')){$r.ContentType='application/javascript'};$r.StatusCode=200;$bytes=[Text.Encoding]::UTF8.GetBytes($content);$r.OutputStream.Write($bytes,0,$bytes.Length)}else{$r.StatusCode=404;$bytes=[Text.Encoding]::UTF8.GetBytes('File not found');$r.OutputStream.Write($bytes,0,$bytes.Length)};$r.Close()}"
)

timeout /t 3 /nobreak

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
echo 🛑 Close both windows to stop
pause