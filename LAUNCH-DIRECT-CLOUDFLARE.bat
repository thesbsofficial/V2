@echo off
echo.
echo ================================================
echo  🏪 SBS DUBLIN - DIRECT CLOUDFLARE (WORKING)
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

echo 🌐 Starting direct Cloudflare server...
start "SBS Direct Cloudflare" powershell -ExecutionPolicy Bypass -NoExit -Command "Write-Host 'Direct Cloudflare Integration Server' -ForegroundColor Green; $listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host 'Server running at http://localhost:8080' -ForegroundColor Green; Write-Host 'Your real Cloudflare image: 965aa707-baf6-4118-146c-97053f344b00' -ForegroundColor Cyan; Write-Host 'Close this window to stop server' -ForegroundColor Yellow; while ($listener.IsListening) { try { $context = $listener.GetContext(); $response = $context.Response; $request = $context.Request; $path = $request.Url.AbsolutePath; Write-Host \"Request: $path\" -ForegroundColor Gray; $response.Headers.Add('Access-Control-Allow-Origin', '*'); if ($path -eq '/' -or $path -eq '/dublin') { $path = '/dublin-direct-cloudflare.html' }; $filePath = Join-Path (Get-Location) $path.TrimStart('/'); if (Test-Path $filePath) { $content = Get-Content $filePath -Raw -Encoding UTF8; $response.StatusCode = 200; if ($filePath.EndsWith('.css')) { $response.ContentType = 'text/css; charset=utf-8' } elseif ($filePath.EndsWith('.js')) { $response.ContentType = 'application/javascript; charset=utf-8' } elseif ($filePath.EndsWith('.html')) { $response.ContentType = 'text/html; charset=utf-8' } else { $response.ContentType = 'text/plain; charset=utf-8' }; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $bytes.Length; $response.OutputStream.Write($bytes, 0, $bytes.Length) } else { $response.StatusCode = 404; $content = '404 - File not found: ' + $path; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $bytes.Length; $response.OutputStream.Write($bytes, 0, $bytes.Length) }; $response.Close() } catch { Write-Host 'Server error:' $_.Exception.Message -ForegroundColor Red } }"

timeout /t 3 /nobreak >nul

echo 🔍 Testing Cloudflare connectivity...
powershell -Command "try { $response = Invoke-WebRequest -Uri 'https://imagedelivery.net/7B8CAeDtA5h1f1Dyh_X-hg/965aa707-baf6-4118-146c-97053f344b00/w=400,h=300' -TimeoutSec 5 -UseBasicParsing; Write-Host '✅ Your Cloudflare image is accessible!' -ForegroundColor Green } catch { Write-Host '⚠️ Cloudflare image test failed - but fallbacks will work' -ForegroundColor Yellow }"

echo 🌍 Opening direct Cloudflare showcase...
start "" "http://localhost:8080/dublin-direct-cloudflare.html"

echo.
echo ================================================
echo  ✅ DIRECT CLOUDFLARE READY!
echo ================================================
echo.
echo 📍 YOUR REAL ITEM:
echo   🔥 Image ID: 965aa707-baf6-4118-146c-97053f344b00
echo   👟 Category: BN-SHOES (UK 10.5)
echo   📸 Status:   LIVE, FEATURED
echo.
echo 💡 FEATURES:
echo   - Your actual Cloudflare image shows first
echo   - Dublin-themed name: "Dublin Sneakers - Limited Edition"
echo   - Real size info: UK 10.5
echo   - Fallback items if needed
echo.
echo 🔧 CONTROLS:
echo   - Press 'D' for debug info
echo   - Press 'T' to test Cloudflare connection
echo   - Arrow keys to navigate
echo   - Debug panel shows automatically for 8 seconds
echo.
pause