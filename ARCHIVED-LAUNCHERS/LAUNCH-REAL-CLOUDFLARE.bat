@echo off
echo.
echo ================================================
echo  🏪 SBS DUBLIN - REAL CLOUDFLARE IMAGES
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

echo 🔧 Starting web server with data access...
start "SBS Dublin Real Images" powershell -ExecutionPolicy Bypass -NoExit -Command "Write-Host 'Starting Real Cloudflare Image Server...' -ForegroundColor Green; $listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host 'Server running at http://localhost:8080' -ForegroundColor Green; Write-Host 'Serving real Cloudflare images from items.json' -ForegroundColor Cyan; Write-Host 'Close this window to stop server' -ForegroundColor Yellow; while ($listener.IsListening) { try { $context = $listener.GetContext(); $response = $context.Response; $request = $context.Request; $path = $request.Url.AbsolutePath; Write-Host \"Request: $path\" -ForegroundColor Gray; $response.Headers.Add('Access-Control-Allow-Origin', '*'); $response.Headers.Add('Access-Control-Allow-Methods', 'GET, POST, OPTIONS'); $response.Headers.Add('Access-Control-Allow-Headers', 'Content-Type'); if ($path -eq '/' -or $path -eq '/dublin') { $path = '/SBS-DUBLIN/dublin-real-cloudflare.html' } elseif ($path.StartsWith('/SBS-DUBLIN/')) { $path = $path } elseif ($path.StartsWith('/data/')) { $path = $path } elseif (-not $path.Contains('.')) { $path = '/SBS-DUBLIN' + $path + '.html' } else { $path = '/SBS-DUBLIN' + $path }; $filePath = Join-Path (Get-Location) $path.TrimStart('/'); if (Test-Path $filePath) { $content = Get-Content $filePath -Raw -Encoding UTF8; $response.StatusCode = 200; if ($filePath.EndsWith('.css')) { $response.ContentType = 'text/css; charset=utf-8' } elseif ($filePath.EndsWith('.js')) { $response.ContentType = 'application/javascript; charset=utf-8' } elseif ($filePath.EndsWith('.html')) { $response.ContentType = 'text/html; charset=utf-8' } elseif ($filePath.EndsWith('.json')) { $response.ContentType = 'application/json; charset=utf-8' } else { $response.ContentType = 'text/plain; charset=utf-8' }; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $bytes.Length; $response.OutputStream.Write($bytes, 0, $bytes.Length) } else { $response.StatusCode = 404; $content = '404 - File not found: ' + $path; $bytes = [System.Text.Encoding]::UTF8.GetBytes($content); $response.ContentLength64 = $bytes.Length; $response.OutputStream.Write($bytes, 0, $bytes.Length) }; $response.Close() } catch { Write-Host 'Server error:' $_.Exception.Message -ForegroundColor Red } }"

timeout /t 3 /nobreak >nul

echo 🌍 Opening real Cloudflare showcase...
start "" "http://localhost:8080/dublin-real-cloudflare.html"

echo.
echo ================================================
echo  ✅ REAL CLOUDFLARE IMAGES READY!
echo ================================================
echo.
echo 📍 URLs:
echo   🔥 Real Images: http://localhost:8080/dublin-real-cloudflare.html
echo   📦 Items Data:  http://localhost:8080/data/items.json
echo   🎨 Fallback:    http://localhost:8080/dublin-media-hub-style.html
echo.
echo 💡 FEATURES:
echo   - Loads your actual Cloudflare items from items.json
echo   - Shows real uploaded images with fallbacks
echo   - Dublin-themed names for your inventory
echo   - Press 'D' in browser for debug info
echo   - Press 'R' to reload inventory
echo.
echo 🔍 DEBUG:
echo   - Check browser console for image loading status
echo   - Fallbacks activate if Cloudflare images fail
echo   - Real items show "📸 Real SBS Item" badge
echo.
pause