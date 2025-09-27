# SBS Dublin API Server - Lead Capture Backend
# Handles Dublin streetwear lead capture with Irish validation

param([string]$Port = "9600")

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host " 🏪 SBS DUBLIN API SERVER STARTING..." -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Dublin-specific configuration
$DUBLIN_CONFIG = @{
    deliveryZones = @(
        "Dublin 1", "Dublin 2", "Dublin 3", "Dublin 4", "Dublin 6", "Dublin 6W", 
        "Dublin 7", "Dublin 8", "Dublin 9", "Dublin 10", "Dublin 11", "Dublin 12",
        "Dublin 13", "Dublin 14", "Dublin 15", "Dublin 16", "Dublin 18", "Dublin 20",
        "Dublin 22", "Dublin 24", "Dún Laoghaire", "Blackrock", "Dalkey", "Killiney"
    )
    phonePattern = "^\+353\s?[1-9][0-9\s-]{7,10}$"
    businessHours = @{
        open = 9
        close = 21
    }
}

# Data storage setup - now in root directory
$LEADS_FILE = ".\dublin-leads.json"
if (!(Test-Path $LEADS_FILE)) {
    @{ value = @(); count = 0 } | ConvertTo-Json | Set-Content $LEADS_FILE -Encoding UTF8
}

# Irish phone validation
function Test-IrishPhone {
    param([string]$Phone)
    
    if ([string]::IsNullOrWhiteSpace($Phone)) { return $false }
    
    # Clean the phone number
    $cleanPhone = $Phone -replace '\s', '' -replace '-', ''
    
    # Check Irish mobile (+353 8X) or landline (+353 1) patterns
    return $cleanPhone -match '^\+353[18][0-9]{7,8}$'
}

# Dublin address validation
function Test-DublinAddress {
    param([string]$Address)
    
    if ([string]::IsNullOrWhiteSpace($Address)) { return $false }
    
    $dublinKeywords = @("dublin", "dún laoghaire", "blackrock", "dalkey", "killiney", "rathmines", "ranelagh", "ballsbridge", "donnybrook", "sandymount", "ringsend", "irishtown", "ballybough", "drumcondra", "glasnevin", "cabra", "phibsborough", "stoneybatter", "smithfield", "temple bar", "grafton", "stephens green", "merrion", "fitzwilliam", "leeson", "baggot", "mount street")
    
    $lowerAddress = $Address.ToLower()
    return $dublinKeywords | Where-Object { $lowerAddress.Contains($_) } | Measure-Object | Select-Object -ExpandProperty Count -gt 0
}

# Lead processing with Dublin validation
function New-DublinLead {
    param(
        [string]$Name,
        [string]$Email, 
        [string]$Phone,
        [string]$Address,
        [string]$Interest,
        [bool]$Consent,
        [string]$Source = "dublin-showcase"
    )
    
    # Validation
    $errors = @()
    
    if ([string]::IsNullOrWhiteSpace($Name)) { $errors += "Name is required" }
    if ([string]::IsNullOrWhiteSpace($Email) -or $Email -notmatch '^[^@]+@[^@]+\.[^@]+$') { $errors += "Valid email is required" }
    if (!(Test-IrishPhone -Phone $Phone)) { $errors += "Irish phone number required (+353 format)" }
    if (!(Test-DublinAddress -Address $Address)) { $errors += "Dublin address required" }
    if (!$Consent) { $errors += "Consent is required" }
    
    if ($errors.Count -gt 0) {
        return @{ success = $false; errors = $errors }
    }
    
    # Create lead
    $leadId = "DUB" + (Get-Date -Format "yyyyMMdd") + "-" + [System.Guid]::NewGuid().ToString().Substring(0,8).ToUpper()
    
    $lead = @{
        id = $leadId
        name = $Name.Trim()
        email = $Email.Trim().ToLower()
        phone = $Phone.Trim()
        address = $Address.Trim()
        interest = $Interest.Trim()
        consent = $Consent
        source = $Source
        status = "new"
        priority = if($Interest -like "*limited*" -or $Interest -like "*featured*") { "high" } else { "normal" }
        createdAt = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss.fffzzz")
        dublinZone = ($DUBLIN_CONFIG.deliveryZones | Where-Object { $Address.ToLower().Contains($_.ToLower()) } | Select-Object -First 1)
        followUpDue = (Get-Date).AddHours(24).ToString("yyyy-MM-ddTHH:mm:ss.fffzzz")
    }
    
    # Save lead
    try {
        $leadsData = Get-Content $LEADS_FILE -Raw | ConvertFrom-Json
        $leadsData.value += $lead
        $leadsData.count = $leadsData.value.Count
        
        $leadsData | ConvertTo-Json -Depth 10 | Set-Content $LEADS_FILE -Encoding UTF8
        
        Write-Host "✅ New Dublin lead: $leadId - $Name ($Phone)" -ForegroundColor Green
        
        return @{ success = $true; leadId = $leadId; lead = $lead }
    }
    catch {
        Write-Host "❌ Failed to save lead: $($_.Exception.Message)" -ForegroundColor Red
        return @{ success = $false; error = "Failed to save lead" }
    }
}

# HTTP Server setup
try {
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://localhost:$Port/")
    $listener.Start()
    
    Write-Host "🟢 Dublin API Server running on localhost:$Port" -ForegroundColor Green
    Write-Host "📱 Endpoints available:" -ForegroundColor Yellow
    Write-Host "   POST /api/leads - Submit Dublin lead" -ForegroundColor White
    Write-Host "   GET  /api/leads - List Dublin leads" -ForegroundColor White  
    Write-Host "   GET  /api/health - Server health check" -ForegroundColor White
    Write-Host "   GET  /api/zones - Dublin delivery zones" -ForegroundColor White
    Write-Host ""
    Write-Host "🏪 Dublin Business Features:" -ForegroundColor Cyan
    Write-Host "   ✅ Irish phone validation (+353)" -ForegroundColor Green
    Write-Host "   ✅ Dublin address validation" -ForegroundColor Green
    Write-Host "   ✅ Delivery zone detection" -ForegroundColor Green
    Write-Host "   ✅ Priority lead classification" -ForegroundColor Green
    Write-Host "   ✅ 24-hour follow-up scheduling" -ForegroundColor Green
    Write-Host ""
    
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        # CORS headers
        $response.Headers.Add("Access-Control-Allow-Origin", "*")
        $response.Headers.Add("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        $response.Headers.Add("Access-Control-Allow-Headers", "Content-Type")
        
        $path = $request.Url.AbsolutePath
        $method = $request.HttpMethod
        
        Write-Host "📥 $method $path" -ForegroundColor Gray
        
        try {
            # Handle preflight requests
            if ($method -eq "OPTIONS") {
                $response.StatusCode = 200
                $response.Close()
                continue
            }
            
            # Route handling
            switch -Regex ($path) {
                "^/api/health$" {
                    $healthData = @{
                        status = "healthy"
                        service = "Dublin API"
                        version = "1.0"
                        uptime = [math]::Round(((Get-Date) - (Get-Process -Id $PID).StartTime).TotalMinutes, 2)
                        leadsCount = (Get-Content $LEADS_FILE | ConvertFrom-Json).count
                        dublinZones = $DUBLIN_CONFIG.deliveryZones.Count
                    }
                    
                    $jsonResponse = $healthData | ConvertTo-Json
                    $response.StatusCode = 200
                    $response.ContentType = "application/json"
                }
                
                "^/api/zones$" {
                    $zonesData = @{
                        zones = $DUBLIN_CONFIG.deliveryZones
                        count = $DUBLIN_CONFIG.deliveryZones.Count
                        coverage = "Greater Dublin Area"
                    }
                    
                    $jsonResponse = $zonesData | ConvertTo-Json
                    $response.StatusCode = 200
                    $response.ContentType = "application/json"
                }
                
                "^/api/leads$" {
                    if ($method -eq "POST") {
                        # Handle lead submission
                        $reader = New-Object System.IO.StreamReader($request.InputStream)
                        $requestBody = $reader.ReadToEnd()
                        $reader.Close()
                        
                        $leadData = $requestBody | ConvertFrom-Json
                        
                        $result = New-DublinLead -Name $leadData.name -Email $leadData.email -Phone $leadData.phone -Address $leadData.address -Interest $leadData.interest -Consent $leadData.consent -Source $leadData.source
                        
                        $jsonResponse = $result | ConvertTo-Json -Depth 5
                        $response.StatusCode = if($result.success) { 201 } else { 400 }
                        $response.ContentType = "application/json"
                    }
                    elseif ($method -eq "GET") {
                        # List leads
                        $leadsData = Get-Content $LEADS_FILE | ConvertFrom-Json
                        $jsonResponse = $leadsData | ConvertTo-Json -Depth 10
                        $response.StatusCode = 200
                        $response.ContentType = "application/json"
                    }
                    else {
                        $response.StatusCode = 405
                        $jsonResponse = @{ error = "Method not allowed" } | ConvertTo-Json
                    }
                }
                
                default {
                    $response.StatusCode = 404
                    $jsonResponse = @{ error = "Endpoint not found"; path = $path } | ConvertTo-Json
                    $response.ContentType = "application/json"
                }
            }
            
            # Send response
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($jsonResponse)
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
            
        }
        catch {
            Write-Host "❌ Error processing request: $($_.Exception.Message)" -ForegroundColor Red
            $response.StatusCode = 500
            $errorResponse = @{ error = "Internal server error" } | ConvertTo-Json
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($errorResponse)
            $response.ContentLength64 = $bytes.Length  
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        }
        finally {
            $response.Close()
        }
    }
}
catch {
    Write-Host "❌ Failed to start Dublin API server: $($_.Exception.Message)" -ForegroundColor Red
    Read-Host "Press Enter to exit"
}
finally {
    if ($listener) {
        $listener.Stop()
        Write-Host "🛑 Dublin API server stopped" -ForegroundColor Yellow
    }
}