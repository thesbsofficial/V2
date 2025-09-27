# Simple SBS Dublin API - Fixed Version
param([int]$Port = 9600)

Write-Host "🚀 Starting SBS Dublin API on port $Port..." -ForegroundColor Green

# Kill any existing process on this port
$existing = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue
if ($existing) {
    Write-Host "⚠️ Port $Port in use, stopping existing process..." -ForegroundColor Yellow
    Stop-Process -Id $existing.OwningProcess -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
}

# Simple data
$SBS_DATA = @{
    categories = @{
        "BN-CLOTHES" = "Brand New • Clothes"
        "BN-SHOES" = "Brand New • Shoes"
        "PO-CLOTHES" = "Pre-Owned • Clothes" 
        "PO-SHOES" = "Pre-Owned • Shoes"
    }
    tags = @{
        status = @("FEATURED", "SALE", "NEW", "TRENDING")
        style = @("men", "unisex", "hoodie", "sneaker")
        color = @("black", "white", "grey", "green")
    }
}

# Create data directory
if (!(Test-Path ".\data")) { mkdir ".\data" | Out-Null }
if (!(Test-Path ".\data\leads.json")) { "[]" | Out-File ".\data\leads.json" -Encoding utf8 }

# Simple HTTP listener
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")

try {
    $listener.Start()
    Write-Host "✅ SBS Dublin API running at http://localhost:$Port" -ForegroundColor Green
    Write-Host "📍 Endpoints: /api/health, /api/taxonomy, /api/leads" -ForegroundColor Cyan
    Write-Host "🎯 Target: Dublin men 13-30" -ForegroundColor Yellow
    Write-Host ""

    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        # CORS headers
        $response.Headers.Add("Access-Control-Allow-Origin", "*")
        $response.Headers.Add("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        $response.Headers.Add("Access-Control-Allow-Headers", "Content-Type")
        
        if ($request.HttpMethod -eq "OPTIONS") {
            $response.StatusCode = 200
            $response.Close()
            continue
        }
        
        $path = $request.Url.AbsolutePath
        Write-Host "$(Get-Date -Format 'HH:mm:ss') $($request.HttpMethod) $path" -ForegroundColor Gray
        
        try {
            $responseText = ""
            $statusCode = 200
            
            switch -Regex ($path) {
                "^/api/health$" {
                    $health = @{
                        status = "healthy"
                        version = "SBS-Dublin-v1.0"
                        integration = "active"
                        timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffZ")
                    } | ConvertTo-Json
                    $responseText = $health
                    $response.ContentType = "application/json"
                }
                
                "^/api/taxonomy$" {
                    $taxonomy = $SBS_DATA | ConvertTo-Json -Depth 5
                    $responseText = $taxonomy
                    $response.ContentType = "application/json"
                }
                
                "^/api/leads$" {
                    if ($request.HttpMethod -eq "POST") {
                        $reader = New-Object System.IO.StreamReader($request.InputStream)
                        $body = $reader.ReadToEnd()
                        $reader.Close()
                        
                        try {
                            $leadData = $body | ConvertFrom-Json
                            
                            # Simple validation
                            if (!$leadData.name -or !$leadData.email -or !$leadData.consent) {
                                $responseText = @{ success = $false; error = "Name, email, and consent required" } | ConvertTo-Json
                                $statusCode = 400
                            } else {
                                # Generate lead ID
                                $leadId = "LEAD-D$(Get-Date -Format 'MMddHHmm')-$(Get-Random -Min 1000 -Max 9999)"
                                
                                # Save lead
                                $lead = @{
                                    id = $leadId
                                    timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffZ")
                                    name = $leadData.name
                                    email = $leadData.email
                                    phone = $leadData.phone
                                    address = $leadData.address
                                    interest = $leadData.interest
                                    consent = $leadData.consent
                                }
                                
                                $leads = Get-Content ".\data\leads.json" | ConvertFrom-Json
                                $leads += $lead
                                $leads | ConvertTo-Json -Depth 5 | Set-Content ".\data\leads.json"
                                
                                Write-Host "✅ Lead saved: $leadId" -ForegroundColor Green
                                
                                $responseText = @{
                                    success = $true
                                    leadId = $leadId
                                    message = "Thanks! We'll be in touch about Dublin streetwear."
                                } | ConvertTo-Json
                            }
                        } catch {
                            $responseText = @{ success = $false; error = "Invalid JSON data" } | ConvertTo-Json
                            $statusCode = 400
                        }
                        $response.ContentType = "application/json"
                    } else {
                        $statusCode = 405
                        $responseText = "Method not allowed"
                    }
                }
                
                default {
                    $statusCode = 404
                    $responseText = "Not found"
                }
            }
            
            $response.StatusCode = $statusCode
            $buffer = [System.Text.Encoding]::UTF8.GetBytes($responseText)
            $response.ContentLength64 = $buffer.Length
            $response.OutputStream.Write($buffer, 0, $buffer.Length)
            
        } catch {
            Write-Host "❌ Error: $($_.Exception.Message)" -ForegroundColor Red
            $response.StatusCode = 500
        } finally {
            $response.Close()
        }
    }
} catch {
    Write-Host "❌ Server error: $($_.Exception.Message)" -ForegroundColor Red
} finally {
    if ($listener -and $listener.IsListening) {
        $listener.Stop()
        Write-Host "🛑 API stopped" -ForegroundColor Yellow
    }
}