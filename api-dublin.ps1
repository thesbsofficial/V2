# ========================================================================
# SBS DUBLIN STREETWEAR API - SIMPLE VERSION
# This is the backend that handles lead capture and SBS integration
# ========================================================================

param([string]$Port = "9600")

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host " 🚀 SBS DUBLIN API STARTING..." -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Simple SBS taxonomy (from your TAG-TAXONOMY.md)
$SBS_CATEGORIES = @{
    "BN-CLOTHES" = "Brand New • Clothes"
    "BN-SHOES"   = "Brand New • Shoes"  
    "PO-CLOTHES" = "Pre-Owned • Clothes"
    "PO-SHOES"   = "Pre-Owned • Shoes"
}

$SBS_TAGS = @{
    status = @("FEATURED", "SALE", "NEW", "TRENDING", "STAFF-PICKS")
    style = @("men", "unisex", "hoodie", "sneaker", "tracksuit", "tee")
    color = @("black", "white", "grey", "navy", "red", "blue", "green")
}

# Data storage
$DATA_DIR = ".\data"
if (!(Test-Path $DATA_DIR)) { New-Item -ItemType Directory -Path $DATA_DIR | Out-Null }

$LEADS_FILE = ".\data\leads.json"
if (!(Test-Path $LEADS_FILE)) { "[]" | Out-File -FilePath $LEADS_FILE -Encoding utf8 }

# Simple validation functions
function Test-IrishPhone($phone) {
    if (!$phone) { return $true } # Optional field
    return $phone -match '^(\+353|0)(85|86|87|89|1)\d{7,8}$'
}

function Test-DublinAddress($address) {
    if (!$address) { return $true } # Optional field
    return $address -imatch "(dublin|d\d{1,2}|grafton|temple|trinity)"
}

# HTTP Server
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")

try {
    $listener.Start()
    
    Write-Host "📡 SBS Dublin API running on port $Port" -ForegroundColor Green
    Write-Host "🏷️ SBS Categories: $($SBS_CATEGORIES.Keys -join ', ')" -ForegroundColor Cyan
    Write-Host "🎯 Target: Dublin men 13-30" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "📍 Endpoints:" -ForegroundColor White
    Write-Host "  GET  /api/health" -ForegroundColor Gray
    Write-Host "  GET  /api/taxonomy" -ForegroundColor Gray  
    Write-Host "  POST /api/leads" -ForegroundColor Gray
    Write-Host ""
    Write-Host "✅ Ready for requests..." -ForegroundColor Green
    Write-Host ""

    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        # CORS
        $response.Headers.Add("Access-Control-Allow-Origin", "*")
        $response.Headers.Add("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        $response.Headers.Add("Access-Control-Allow-Headers", "Content-Type")
        
        if ($request.HttpMethod -eq "OPTIONS") {
            $response.StatusCode = 200
            $response.Close()
            continue
        }
        
        $url = $request.Url.AbsolutePath.ToLower()
        Write-Host "$(Get-Date -Format 'HH:mm:ss') $($request.HttpMethod) $url" -ForegroundColor Gray
        
        try {
            switch ($url) {
                "/api/health" {
                    $health = @{
                        status = "healthy"
                        version = "SBS-Dublin-v1.0"
                        integration = "SBS-TAXONOMY"
                        categories = $SBS_CATEGORIES.Keys
                    } | ConvertTo-Json
                    
                    $buffer = [System.Text.Encoding]::UTF8.GetBytes($health)
                    $response.ContentType = "application/json"
                    $response.StatusCode = 200
                    $response.ContentLength64 = $buffer.Length
                    $response.OutputStream.Write($buffer, 0, $buffer.Length)
                }
                
                "/api/taxonomy" {
                    $taxonomy = @{
                        categories = $SBS_CATEGORIES
                        tags = $SBS_TAGS
                        version = "2025-09-26"
                        target_market = "dublin-men-13-30"
                    } | ConvertTo-Json -Depth 5
                    
                    $buffer = [System.Text.Encoding]::UTF8.GetBytes($taxonomy)
                    $response.ContentType = "application/json"
                    $response.StatusCode = 200
                    $response.ContentLength64 = $buffer.Length
                    $response.OutputStream.Write($buffer, 0, $buffer.Length)
                }
                
                "/api/leads" {
                    if ($request.HttpMethod -eq "POST") {
                        $reader = New-Object System.IO.StreamReader($request.InputStream)
                        $body = $reader.ReadToEnd()
                        $lead_data = $body | ConvertFrom-Json
                        
                        # Validation
                        $errors = @()
                        if (!$lead_data.name) { $errors += "Name required" }
                        if (!$lead_data.email -or $lead_data.email -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') { $errors += "Valid email required" }
                        if (!$lead_data.consent) { $errors += "Consent required" }
                        if ($lead_data.phone -and !(Test-IrishPhone $lead_data.phone)) { $errors += "Invalid Irish phone number" }
                        if ($lead_data.address -and !(Test-DublinAddress $lead_data.address)) { $errors += "Please provide Dublin address" }
                        
                        if ($errors.Count -gt 0) {
                            $error_response = @{ success = $false; error = $errors -join ", " } | ConvertTo-Json
                            $buffer = [System.Text.Encoding]::UTF8.GetBytes($error_response)
                            $response.ContentType = "application/json"
                            $response.StatusCode = 400
                            $response.ContentLength64 = $buffer.Length
                            $response.OutputStream.Write($buffer, 0, $buffer.Length)
                        } else {
                            # Save lead
                            $lead_id = "LEAD-D$(Get-Date -Format 'MMddHHmm')-$(Get-Random -Min 1000 -Max 9999)"
                            
                            $lead_record = @{
                                id = $lead_id
                                timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffZ")
                                name = $lead_data.name
                                email = $lead_data.email
                                phone = $lead_data.phone
                                address = $lead_data.address
                                interest = $lead_data.interest
                                consent = $lead_data.consent
                                sbs_integration = $true
                            }
                            
                            $leads = Get-Content $LEADS_FILE | ConvertFrom-Json
                            $leads += $lead_record
                            $leads | ConvertTo-Json -Depth 5 | Set-Content $LEADS_FILE
                            
                            Write-Host "✅ Lead captured: $lead_id" -ForegroundColor Green
                            
                            $success_response = @{
                                success = $true
                                leadId = $lead_id
                                message = "Thanks! We'll be in touch about Dublin streetwear."
                                sbs_match = $true
                            } | ConvertTo-Json
                            
                            $buffer = [System.Text.Encoding]::UTF8.GetBytes($success_response)
                            $response.ContentType = "application/json"
                            $response.StatusCode = 200
                            $response.ContentLength64 = $buffer.Length
                            $response.OutputStream.Write($buffer, 0, $buffer.Length)
                        }
                    } else {
                        $response.StatusCode = 405
                    }
                }
                
                default {
                    $response.StatusCode = 404
                }
            }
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
    if ($listener.IsListening) {
        $listener.Stop()
    }
    Write-Host "🛑 SBS Dublin API stopped" -ForegroundColor Yellow
}