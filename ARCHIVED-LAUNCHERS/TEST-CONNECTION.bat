@echo off
echo.
echo ================================================
echo  🔍 SBS DUBLIN CONNECTION TESTER
echo ================================================
echo.

echo 🔍 Testing connections...
echo.

echo 📡 Testing Web Server (Port 8080):
powershell -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:8080/' -TimeoutSec 3 -UseBasicParsing; Write-Host '✅ Web server responding' -ForegroundColor Green; Write-Host '   Status:' $response.StatusCode } catch { Write-Host '❌ Web server not responding' -ForegroundColor Red; Write-Host '   Error:' $_.Exception.Message }"

echo.
echo 📡 Testing API Server (Port 9600):
powershell -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:9600/api/health' -TimeoutSec 3 -UseBasicParsing; Write-Host '✅ API server responding' -ForegroundColor Green; Write-Host '   Status:' $response.StatusCode } catch { Write-Host '❌ API server not responding' -ForegroundColor Red; Write-Host '   Error:' $_.Exception.Message }"

echo.
echo 📡 Testing specific Dublin page:
powershell -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:8080/dublin-media-hub-style.html' -TimeoutSec 3 -UseBasicParsing; Write-Host '✅ Dublin page found' -ForegroundColor Green; Write-Host '   Size:' $response.Content.Length 'bytes' } catch { Write-Host '❌ Dublin page not found' -ForegroundColor Red; Write-Host '   Error:' $_.Exception.Message }"

echo.
echo 🔧 Process Check:
tasklist | findstr /i "powershell" && echo ✅ PowerShell processes running || echo ❌ No PowerShell processes

echo.
echo 🌐 Port Check:
netstat -an | findstr ":8080" && echo ✅ Port 8080 in use || echo ❌ Port 8080 not in use
netstat -an | findstr ":9600" && echo ✅ Port 9600 in use || echo ❌ Port 9600 not in use

echo.
echo 💡 If all tests pass, try:
echo    http://localhost:8080/dublin-media-hub-style.html
echo.
echo 💡 If tests fail:
echo    1. Run LAUNCH-SUPER-SIMPLE.bat
echo    2. Wait for both PowerShell windows to show "Ready"
echo    3. Run this test again
echo.
pause