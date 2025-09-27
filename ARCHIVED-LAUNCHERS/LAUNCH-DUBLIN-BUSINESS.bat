@echo off
echo.
echo ================================================
echo  🏪 SBS DUBLIN - BUSINESS READY (WITH LEADS API)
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

echo 🔧 Starting Dublin Lead Capture API...
start "Dublin Leads API" powershell -ExecutionPolicy Bypass -NoExit -Command "& '.\api-dublin-leads.ps1'"

timeout /t 5 /nobreak >nul

echo 🌐 Starting Dublin Showcase Server...
start "Dublin Showcase" powershell -ExecutionPolicy Bypass -NoExit -Command "Write-Host 'Dublin Showcase Server with Lead API' -ForegroundColor Green; $listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host 'Showcase running at http://localhost:8080' -ForegroundColor Green; Write-Host 'Lead API running at http://localhost:9600' -ForegroundColor Cyan; Write-Host 'Your Cloudflare item: 965aa707-baf6-4118-146c-97053f344b00' -ForegroundColor Yellow; Write-Host 'Close this window to stop server' -ForegroundColor Red; while ($listener.IsListening) { try { $context = $listener.GetContext(); $response = $context.Response; $request = $context.Request; $path = $request.Url.AbsolutePath; Write-Host \"Request: $path\" -ForegroundColor Gray; $response.Headers.Add('Access-Control-Allow-Origin', '*'); if ($path -eq '/' -or $path -eq '/dublin') { $path = '/dublin-direct-cloudflare.html' }; $filePath = Join-Path (Get-Location) $path.TrimStart('/'); if (Test-Path $filePath) { $content = Get-Content $filePath -Raw -Encoding UTF8; $response.StatusCode = 200; if ($filePath.EndsWith('.css')) { $response.ContentType = 'text/css; charset=utf-8' } elseif ($filePath.EndsWith('.js')) { $response.ContentType = 'application/javascript; charset=utf-8' } elseif ($filePath.EndsWith('.html')) { $response.ContentType = 'text/html; charset=utf-8' } else { $response.ContentType = 'text/plain; charset=utf-8' }; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $bytes.Length; $response.OutputStream.Write($bytes, 0, $bytes.Length) } else { $response.StatusCode = 404; $content = '404 - File not found: ' + $path; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $bytes.Length; $response.OutputStream.Write($bytes, 0, $bytes.Length) }; $response.Close() } catch { Write-Host 'Server error:' $_.Exception.Message -ForegroundColor Red } }"

timeout /t 3 /nobreak >nul

echo 🔍 Testing Dublin APIs...
powershell -Command "try { $health = Invoke-WebRequest -Uri 'http://localhost:9600/api/health' -TimeoutSec 5 -UseBasicParsing | ConvertFrom-Json; Write-Host '✅ Lead API ready - ' $health.leadsCount ' leads stored' -ForegroundColor Green } catch { Write-Host '⚠️ Lead API starting...' -ForegroundColor Yellow }"

powershell -Command "try { $zones = Invoke-WebRequest -Uri 'http://localhost:9600/api/zones' -TimeoutSec 5 -UseBasicParsing | ConvertFrom-Json; Write-Host '✅ Dublin zones ready - ' $zones.count ' delivery areas' -ForegroundColor Green } catch { Write-Host '⚠️ Zones API starting...' -ForegroundColor Yellow }"

echo 🌍 Opening Dublin Business Showcase...
start "" "http://localhost:8080/dublin-direct-cloudflare.html"

echo.
echo ================================================
echo  ✅ DUBLIN BUSINESS SYSTEM READY!
echo ================================================
echo.
echo 📍 BUSINESS ENDPOINTS:
echo   🏪 Showcase:    http://localhost:8080/dublin-direct-cloudflare.html
echo   📋 Lead API:    http://localhost:9600/api/leads
echo   🗺️  Zones API:   http://localhost:9600/api/zones
echo   ❤️  Health:      http://localhost:9600/api/health
echo.
echo 🏪 DUBLIN FEATURES:
echo   ✅ Real Cloudflare image (UK 10.5 sneakers)
echo   ✅ Irish phone validation (+353)
echo   ✅ Dublin address validation
echo   ✅ Delivery zone detection
echo   ✅ Lead priority classification
echo   ✅ 24-hour follow-up scheduling
echo.
echo 💼 BUSINESS OPERATIONS:
echo   - Leads saved to: ../data/dublin-leads.json
echo   - Auto-assigns Dublin zones
echo   - High priority for "limited" items
echo   - Follow-up reminders in 24 hours
echo.
echo 🔧 DEBUG:
echo   - Press 'D' in browser for debug panel
echo   - Check PowerShell windows for API logs
echo   - Lead submissions create unique Dublin IDs
echo.
pause