# ========================================================================
# SBS DUBLIN STREETWEAR - LEADS API ENDPOINT
# Purpose: Handle lead capture from guest users (Week 1 MVP)
# Philosophy: "Showcase, Not Checkout" - Focus on lead generation
# ========================================================================

param(
    [string]$Port = "9600",
    [switch]$Debug = $false
)

# Configuration
$API_CONFIG = @{
    Port = $Port
    DataDir = ".\data"
    LeadsFile = ".\data\leads.json"
    AuditFile = ".\data\audit.json"
    LogFile = ".\data\api.log"
    MaxLeadsPerSession = 5
    RateLimitMinutes = 10
    DublinPostcodes = @("D01", "D02", "D03", "D04", "D05", "D06", "D07", "D08", "D09", "D10", "D11", "D12", "D13", "D14", "D15", "D16", "D17", "D18", "D20", "D22", "D24")
}

# Initialize data directory and files
function Initialize-DataStorage {
    if (!(Test-Path $API_CONFIG.DataDir)) {
        New-Item -ItemType Directory -Path $API_CONFIG.DataDir | Out-Null
        Write-Host "✅ Created data directory: $($API_CONFIG.DataDir)" -ForegroundColor Green
    }
    
    if (!(Test-Path $API_CONFIG.LeadsFile)) {
        "[]" | Out-File -FilePath $API_CONFIG.LeadsFile -Encoding utf8
        Write-Host "✅ Initialized leads storage: $($API_CONFIG.LeadsFile)" -ForegroundColor Green
    }
    
    if (!(Test-Path $API_CONFIG.AuditFile)) {
        "[]" | Out-File -FilePath $API_CONFIG.AuditFile -Encoding utf8
        Write-Host "✅ Initialized audit log: $($API_CONFIG.AuditFile)" -ForegroundColor Green
    }
}

# Logging function
function Write-ApiLog {
    param([string]$Message, [string]$Level = "INFO")
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"
    
    # Write to console
    $color = switch ($Level) {
        "ERROR" { "Red" }
        "WARN" { "Yellow" }
        "INFO" { "Cyan" }
        "DEBUG" { "Gray" }
        default { "White" }
    }
    Write-Host $logEntry -ForegroundColor $color
    
    # Write to log file
    $logEntry | Add-Content -Path $API_CONFIG.LogFile -Encoding utf8
}

# JSON helper functions
function Get-JsonData {
    param([string]$FilePath)
    
    try {
        $content = Get-Content -Path $FilePath -Raw -Encoding utf8
        if ([string]::IsNullOrWhiteSpace($content)) { 
            return @() 
        }
        return ConvertFrom-Json $content
    } catch {
        Write-ApiLog "Error reading JSON file '$FilePath': $_" -Level "ERROR"
        return @()
    }
}

function Set-JsonData {
    param([string]$FilePath, [object]$Data)
    
    try {
        $json = $Data | ConvertTo-Json -Depth 10 -Compress:$false
        $json | Out-File -FilePath $FilePath -Encoding utf8
        return $true
    } catch {
        Write-ApiLog "Error writing JSON file '$FilePath': $_" -Level "ERROR"
        return $false
    }
}

# Validation functions
function Test-IrishPhoneNumber {
    param([string]$Phone)
    
    if ([string]::IsNullOrEmpty($Phone)) { return $false }
    
    # Remove all non-digits
    $cleanPhone = $Phone -replace '\D', ''
    
    # Check Irish phone patterns
    $patterns = @(
        '^353[1-9][0-9]{7,8}$',  # +353 format
        '^0[1-9][0-9]{7,8}$',    # 0XX format
        '^[1-9][0-9]{7,8}$'      # XXX format (assumed Irish)
    )
    
    foreach ($pattern in $patterns) {
        if ($cleanPhone -match $pattern) {
            return $true
        }
    }
    
    return $false
}

function Test-DublinAddress {
    param([string]$Address)
    
    if ([string]::IsNullOrEmpty($Address) -or $Address.Length -lt 10) {
        return $false
    }
    
    $addressLower = $Address.ToLower()
    
    # Check for Dublin keywords
    $dublinKeywords = @("dublin", "rathmines", "temple bar", "smithfield", "ballsbridge", "ringsend", "clontarf", "drumcondra", "phibsborough", "stoneybatter")
    
    foreach ($keyword in $dublinKeywords) {
        if ($addressLower.Contains($keyword)) {
            return $true
        }
    }
    
    # Check for Dublin postcodes
    foreach ($postcode in $API_CONFIG.DublinPostcodes) {
        if ($addressLower.Contains($postcode.ToLower())) {
            return $true
        }
    }
    
    return $false
}

function Test-SocialHandle {
    param([string]$Handle)
    
    if ([string]::IsNullOrEmpty($Handle)) {
        return $true  # Optional field
    }
    
    # Remove @ symbol if present
    $cleanHandle = $Handle -replace '^@', ''
    
    # Basic validation: 1-30 characters, alphanumeric + underscore/dot
    return ($cleanHandle -match '^[a-zA-Z0-9._]{1,30}$')
}

# Rate limiting
$RateLimitStore = @{}

function Test-RateLimit {
    param([string]$ClientIP, [string]$SessionId)
    
    $key = "$ClientIP-$SessionId"
    $now = Get-Date
    
    if ($RateLimitStore.ContainsKey($key)) {
        $lastRequest = $RateLimitStore[$key].LastRequest
        $requestCount = $RateLimitStore[$key].Count
        
        # Reset if outside time window
        if (($now - $lastRequest).TotalMinutes -gt $API_CONFIG.RateLimitMinutes) {
            $RateLimitStore[$key] = @{
                LastRequest = $now
                Count = 1
            }
            return $true
        }
        
        # Check if exceeded limit
        if ($requestCount -ge $API_CONFIG.MaxLeadsPerSession) {
            Write-ApiLog "Rate limit exceeded for $key" -Level "WARN"
            return $false
        }
        
        # Increment counter
        $RateLimitStore[$key].Count++
        $RateLimitStore[$key].LastRequest = $now
    } else {
        # First request
        $RateLimitStore[$key] = @{
            LastRequest = $now
            Count = 1
        }
    }
    
    return $true
}

# Lead processing
function New-LeadEntry {
    param([hashtable]$LeadData, [string]$ClientIP)
    
    # Generate unique ID
    $leadId = "LEAD_$(Get-Date -Format 'yyyyMMdd_HHmmss')_$((Get-Random -Maximum 9999).ToString('0000'))"
    
    # Create standardized lead object
    $lead = @{
        id = $leadId
        timestamp = (Get-Date).ToString('o')
        clientIP = $ClientIP
        
        # Contact information
        phone = $LeadData.phone -replace '\D', '' # Store only digits
        social = if ($LeadData.social) { $LeadData.social -replace '^@', '' } else { $null }
        address = $LeadData.address
        
        # Item information
        itemId = $LeadData.itemId
        itemName = $LeadData.itemName
        
        # Session data
        sessionId = $LeadData.sessionId
        source = $LeadData.source
        referrer = $LeadData.referrer
        userAgent = $LeadData.userAgent
        
        # Privacy compliance
        consentGiven = $true
        consentTimestamp = (Get-Date).ToString('o')
        gdprCompliant = $true
        
        # Status tracking
        status = "new"
        contactAttempts = 0
        lastContactAttempt = $null
        converted = $false
        
        # Dublin-specific
        deliveryZone = Get-DublinDeliveryZone $LeadData.address
        estimatedDeliveryTime = "2-4 hours"
        paymentMethod = "cash_on_delivery"
    }
    
    return $lead
}

function Get-DublinDeliveryZone {
    param([string]$Address)
    
    $addressLower = $Address.ToLower()
    
    # Map areas to delivery zones
    $zoneMapping = @{
        "city_centre" = @("temple bar", "trinity", "grafton", "henry street", "o'connell")
        "south_dublin" = @("rathmines", "ranelagh", "ballsbridge", "donnybrook", "ringsend")
        "north_dublin" = @("drumcondra", "phibsborough", "clontarf", "fairview", "marino")
        "west_dublin" = @("stoneybatter", "smithfield", "phoenix park", "inchicore")
    }
    
    foreach ($zone in $zoneMapping.Keys) {
        foreach ($keyword in $zoneMapping[$zone]) {
            if ($addressLower.Contains($keyword)) {
                return $zone
            }
        }
    }
    
    return "dublin_general"
}

# Create audit entry
function New-AuditEntry {
    param([string]$Action, [object]$Data, [string]$ClientIP, [string]$Result)
    
    $auditEntry = @{
        timestamp = (Get-Date).ToString('o')
        action = $Action
        clientIP = $ClientIP
        data = $Data
        result = $Result
        sessionId = $Data.sessionId
    }
    
    $auditLog = Get-JsonData $API_CONFIG.AuditFile
    $auditLog += $auditEntry
    
    if (Set-JsonData $API_CONFIG.AuditFile $auditLog) {
        Write-ApiLog "Audit entry created: $Action -> $Result" -Level "DEBUG"
    }
}

# CORS headers
function Add-CorsHeaders {
    param([System.Net.HttpListenerResponse]$Response)
    
    $Response.Headers.Add("Access-Control-Allow-Origin", "*")
    $Response.Headers.Add("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
    $Response.Headers.Add("Access-Control-Allow-Headers", "Content-Type, X-Privacy-Consent, X-Source")
    $Response.Headers.Add("Access-Control-Max-Age", "3600")
}

# Main request handler
function Invoke-ApiRequest {
    param([System.Net.HttpListenerContext]$Context)
    
    $request = $Context.Request
    $response = $Context.Response
    $clientIP = $request.RemoteEndPoint.Address.ToString()
    
    # Add CORS headers
    Add-CorsHeaders $response
    
    # Handle preflight requests
    if ($request.HttpMethod -eq "OPTIONS") {
        $response.StatusCode = 200
        $response.Close()
        return
    }
    
    $method = $request.HttpMethod
    $url = $request.Url.AbsolutePath
    
    Write-ApiLog "$method $url from $clientIP" -Level "INFO"
    
    try {
        switch -Regex ("$method $url") {
            "^POST /api/leads$" {
                Invoke-LeadSubmission $Context
            }
            "^GET /api/leads$" {
                Invoke-GetLeads $Context
            }
            "^GET /api/health$" {
                Invoke-HealthCheck $Context
            }
            default {
                Send-ErrorResponse $response 404 "Endpoint not found"
            }
        }
    } catch {
        Write-ApiLog "Request handling error: $_" -Level "ERROR"
        Send-ErrorResponse $response 500 "Internal server error"
    }
}

# Lead submission handler
function Invoke-LeadSubmission {
    param([System.Net.HttpListenerContext]$Context)
    
    $request = $Context.Request
    $response = $Context.Response
    $clientIP = $request.RemoteEndPoint.Address.ToString()
    
    # Read request body
    $reader = New-Object System.IO.StreamReader($request.InputStream)
    $requestBody = $reader.ReadToEnd()
    $reader.Close()
    
    try {
        $leadData = ConvertFrom-Json $requestBody -AsHashtable
        
        # Validate required fields
        $validationErrors = @()
        
        if (-not (Test-IrishPhoneNumber $leadData.phone)) {
            $validationErrors += "Invalid Irish phone number"
        }
        
        if (-not (Test-DublinAddress $leadData.address)) {
            $validationErrors += "Address must be in Dublin area"
        }
        
        if (-not (Test-SocialHandle $leadData.social)) {
            $validationErrors += "Invalid social media handle"
        }
        
        if (-not $leadData.consent) {
            $validationErrors += "Privacy consent is required"
        }
        
        if ($validationErrors.Count -gt 0) {
            Send-ErrorResponse $response 400 ("Validation failed: " + ($validationErrors -join "; "))
            New-AuditEntry "lead_submission" $leadData $clientIP "validation_failed"
            return
        }
        
        # Check rate limiting
        if (-not (Test-RateLimit $clientIP $leadData.sessionId)) {
            Send-ErrorResponse $response 429 "Too many requests. Please wait before submitting again."
            New-AuditEntry "lead_submission" $leadData $clientIP "rate_limited"
            return
        }
        
        # Create lead entry
        $lead = New-LeadEntry $leadData $clientIP
        
        # Save to storage
        $leads = Get-JsonData $API_CONFIG.LeadsFile
        $leads += $lead
        
        if (Set-JsonData $API_CONFIG.LeadsFile $leads) {
            Write-ApiLog "New lead captured: $($lead.id) for $($lead.itemName)" -Level "INFO"
            
            # Create audit entry
            New-AuditEntry "lead_submission" $leadData $clientIP "success"
            
            # Send success response
            $successResponse = @{
                success = $true
                message = "Lead captured successfully"
                leadId = $lead.id
                estimatedResponse = "2 hours"
                paymentMethod = "Cash on delivery in Dublin"
            }
            
            Send-JsonResponse $response 200 $successResponse
        } else {
            Send-ErrorResponse $response 500 "Failed to save lead data"
            New-AuditEntry "lead_submission" $leadData $clientIP "storage_failed"
        }
        
    } catch {
        Write-ApiLog "Lead submission error: $_" -Level "ERROR"
        Send-ErrorResponse $response 400 "Invalid request data"
        New-AuditEntry "lead_submission" @{error = $_.Exception.Message} $clientIP "error"
    }
}

# Get leads handler (for admin)
function Invoke-GetLeads {
    param([System.Net.HttpListenerContext]$Context)
    
    $response = $Context.Response
    $leads = Get-JsonData $API_CONFIG.LeadsFile
    
    # Return sanitized lead data (remove sensitive info)
    $sanitizedLeads = $leads | ForEach-Object {
        @{
            id = $_.id
            timestamp = $_.timestamp
            itemName = $_.itemName
            status = $_.status
            deliveryZone = $_.deliveryZone
            hasPhone = -not [string]::IsNullOrEmpty($_.phone)
            hasSocial = -not [string]::IsNullOrEmpty($_.social)
            hasAddress = -not [string]::IsNullOrEmpty($_.address)
        }
    }
    
    Send-JsonResponse $response 200 @{
        success = $true
        count = $leads.Count
        leads = $sanitizedLeads
    }
}

# Health check handler
function Invoke-HealthCheck {
    param([System.Net.HttpListenerContext]$Context)
    
    $response = $Context.Response
    $leadsCount = (Get-JsonData $API_CONFIG.LeadsFile).Count
    
    Send-JsonResponse $response 200 @{
        status = "healthy"
        service = "SBS Dublin Streetwear Leads API"
        version = "1.0.0"
        timestamp = (Get-Date).ToString('o')
        leadsCount = $leadsCount
        uptime = if ($Script:StartTime) { (Get-Date) - $Script:StartTime } else { "Unknown" }
    }
}

# Response helpers
function Send-JsonResponse {
    param([System.Net.HttpListenerResponse]$Response, [int]$StatusCode, [object]$Data)
    
    $json = $Data | ConvertTo-Json -Depth 10
    $buffer = [System.Text.Encoding]::UTF8.GetBytes($json)
    
    $Response.StatusCode = $StatusCode
    $Response.ContentType = "application/json; charset=utf-8"
    $Response.ContentLength64 = $buffer.Length
    $Response.OutputStream.Write($buffer, 0, $buffer.Length)
    $Response.Close()
}

function Send-ErrorResponse {
    param([System.Net.HttpListenerResponse]$Response, [int]$StatusCode, [string]$Message)
    
    $errorData = @{
        success = $false
        error = $Message
        timestamp = (Get-Date).ToString('o')
    }
    
    Send-JsonResponse $Response $StatusCode $errorData
}

# ========================================================================
# SERVER STARTUP
# ========================================================================

Write-Host "🚀 SBS Dublin Streetwear - Leads API Server" -ForegroundColor Green
Write-Host "Target: Dublin streetwear enthusiasts aged 13-30" -ForegroundColor Cyan
Write-Host "Philosophy: Showcase, not checkout - Lead capture first" -ForegroundColor Yellow
Write-Host ""

$Script:StartTime = Get-Date

# Initialize storage
Initialize-DataStorage

# Create HTTP listener
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$($API_CONFIG.Port)/")

try {
    $listener.Start()
    Write-ApiLog "🌐 Server started on http://localhost:$($API_CONFIG.Port)" -Level "INFO"
    Write-Host ""
    Write-Host "📋 Available endpoints:" -ForegroundColor White
    Write-Host "  POST /api/leads     - Submit new lead" -ForegroundColor Gray
    Write-Host "  GET  /api/leads     - Get leads (admin)" -ForegroundColor Gray
    Write-Host "  GET  /api/health    - Health check" -ForegroundColor Gray
    Write-Host ""
    Write-Host "💡 Press Ctrl+C to stop the server" -ForegroundColor Yellow
    Write-Host ""
    
    # Main server loop
    while ($listener.IsListening) {
        try {
            $context = $listener.GetContext()
            Invoke-ApiRequest $context
        } catch [System.Net.HttpListenerException] {
            if ($_.Exception.ErrorCode -ne 995) {  # Ignore operation aborted
                Write-ApiLog "Listener error: $_" -Level "ERROR"
            }
            break
        } catch {
            Write-ApiLog "Request error: $_" -Level "ERROR"
        }
    }
    
} catch {
    Write-ApiLog "Server startup error: $_" -Level "ERROR"
    Write-Host "❌ Failed to start server. Check if port $($API_CONFIG.Port) is available." -ForegroundColor Red
} finally {
    if ($listener.IsListening) {
        $listener.Stop()
        Write-ApiLog "🛑 Server stopped" -Level "INFO"
    }
    $listener.Close()
}

Write-Host "👋 SBS Dublin Streetwear API - Goodbye!" -ForegroundColor Green