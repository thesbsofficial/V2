# ========================================================================
# SBS DUBLIN STREETWEAR - ENHANCED LEAD CAPTURE API (SBS INTEGRATED)
# Purpose: Handle guest lead capture with SBS taxonomy & Cloudflare integration
# Integration: Uses SBS tag system from TAG-TAXONOMY.md
# Target: Guest-first Dublin streetwear experience (13-30 demographic)
# ========================================================================

param(
    [int]$Port = 9600,
    [string]$ConfigPath = ".\data\cloudflare.env"
)

# Import SBS Tag Taxonomy (from TAG-TAXONOMY.md)
$SBS_TAXONOMY = @{
    # Core Categories 
    CATEGORIES = @{
        "BN-CLOTHES" = "Brand New • Clothes"
        "BN-SHOES"   = "Brand New • Shoes"  
        "PO-CLOTHES" = "Pre-Owned • Clothes"
        "PO-SHOES"   = "Pre-Owned • Shoes"
    }
    
    # Status Tags for Lead Interest Tracking
    STATUS_TAGS = @(
        "FEATURED", "SALE", "NEW", "TRENDING", "STAFF-PICKS",
        "LIMITED", "BESTSELLER", "PREMIUM", "CLEARANCE"
    )
    
    # Style Tags (Dublin-focused)
    STYLE_TAGS = @(
        "men", "unisex", "tracksuit", "hoodie", "tee", "denim", 
        "jacket", "sneaker", "sandal", "boot", "accessory"
    )
    
    # Color Tags
    COLOR_TAGS = @(
        "black", "white", "grey", "navy", "red", "blue", "green", "beige"
    )
    
    # Size Vocabulary
    CLOTHING_SIZES = @("XS", "S", "M", "L", "XL")
    PREOWNED_SIZES = @(
        "XS", "S", "M", "L", "XL",
        "XS-TOP-S-BOTTOM", "S-TOP-XS-BOTTOM", "S-TOP-M-BOTTOM",
        "M-TOP-S-BOTTOM", "M-TOP-L-BOTTOM", "L-TOP-M-BOTTOM",
        "L-TOP-XL-BOTTOM", "XL-TOP-L-BOTTOM"
    )
    SHOE_SIZES = @(
        "UK-6", "UK-6-5", "UK-7", "UK-7-5", "UK-8", "UK-8-5",
        "UK-9", "UK-9-5", "UK-10", "UK-10-5", "UK-11", "UK-11-5", "UK-12"
    )
    
    # Dublin-specific Location Tags
    DUBLIN_LOCATIONS = @(
        "grafton-street", "temple-bar", "trinity-college", "phoenix-park",
        "dublin-2", "dublin-1", "dublin-4", "dublin-8", "city-centre"
    )
}

# Cloudflare Integration (if config exists)
$CLOUDFLARE_CONFIG = @{}
if (Test-Path $ConfigPath) {
    Write-Host "📦 Loading Cloudflare configuration..." -ForegroundColor Cyan
    Get-Content $ConfigPath | ForEach-Object {
        if ($_ -match '^([^=]+)=(.+)$') {
            $CLOUDFLARE_CONFIG[$matches[1]] = $matches[2]
        }
    }
    Write-Host "✅ Cloudflare config loaded (Account ID present: $($null -ne $CLOUDFLARE_CONFIG.CF_ACCOUNT_ID))" -ForegroundColor Green
}

# Data Storage Configuration
$DATA_DIR = ".\data"
$LEADS_FILE = Join-Path $DATA_DIR "dublin-leads-sbs.json"
$ITEMS_FILE = Join-Path $DATA_DIR "items.json"  # SBS unified inventory
$AUDIT_FILE = Join-Path $DATA_DIR "dublin-audit.json"

# Ensure data directory exists
if (-not (Test-Path $DATA_DIR)) {
    New-Item -ItemType Directory -Path $DATA_DIR -Force | Out-Null
    Write-Host "✅ Created data directory: $DATA_DIR" -ForegroundColor Green
}

# Initialize leads storage with SBS taxonomy metadata
if (-not (Test-Path $LEADS_FILE)) {
    @{
        leads = @()
        metadata = @{
            created = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffZ")
            version = "2.0.0"
            integration = "SBS-TAXONOMY"
            target_market = "Dublin-13-30-streetwear"
            taxonomy_version = "2025-09-26"
            categories = $SBS_TAXONOMY.CATEGORIES.Keys
            supported_tags = $SBS_TAXONOMY.STATUS_TAGS + $SBS_TAXONOMY.STYLE_TAGS + $SBS_TAXONOMY.COLOR_TAGS
        }
    } | ConvertTo-Json -Depth 5 | Set-Content $LEADS_FILE
    Write-Host "✅ Initialized SBS-integrated leads storage" -ForegroundColor Green
}

# Rate limiting storage (in-memory for development)
$script:RATE_LIMITS = @{}

# Enhanced validation functions with SBS integration
function Test-DublinAddress {
    param([string]$Address)
    
    if ([string]::IsNullOrWhiteSpace($Address)) { return $false }
    
    # Dublin validation patterns (enhanced for SBS locations)
    $dublinPatterns = @(
        "dublin \d{1,2}",           # Dublin 2, Dublin 8, etc.
        "dublin city",              # Dublin City
        "dublin centre",            # Dublin Centre  
        "grafton street",           # Grafton Street (SBS location)
        "temple bar",               # Temple Bar (SBS location)
        "trinity college",          # Trinity College
        "phoenix park",             # Phoenix Park
        "o'connell street",         # O'Connell Street
        "stephen's green",          # Stephen's Green
        "dame street",              # Dame Street
        "abbey street",             # Abbey Street
        "henry street"              # Henry Street
    )
    
    foreach ($pattern in $dublinPatterns) {
        if ($Address -imatch $pattern) {
            return $true
        }
    }
    
    return $false
}

function Test-IrishPhone {
    param([string]$Phone)
    
    if ([string]::IsNullOrWhiteSpace($Phone)) { return $false }
    
    # Irish phone patterns (including mobile and landline)
    $Phone = $Phone -replace '[\s\-\(\)]', ''  # Remove spaces, dashes, brackets
    
    $irishPatterns = @(
        '^(085|086|087|089)\d{7}$',     # Mobile numbers
        '^01\d{7}$',                    # Dublin landline
        '^021\d{7}$',                   # Cork landline
        '^091\d{6}$',                   # Galway landline
        '^\+353(85|86|87|89)\d{7}$',    # International mobile
        '^\+3531\d{7}$'                 # International Dublin landline
    )
    
    foreach ($pattern in $irishPatterns) {
        if ($Phone -match $pattern) {
            return $true
        }
    }
    
    return $false
}

function Get-SBSItemByInterest {
    param([string]$Interest)
    
    # Try to fetch from SBS items.json if it exists
    if (Test-Path $ITEMS_FILE) {
        try {
            $items = Get-Content $ITEMS_FILE | ConvertFrom-Json
            
            # Simple matching by item name/description
            $matchedItem = $items | Where-Object { 
                $_.name -ilike "*$Interest*" -or 
                $_.description -ilike "*$Interest*" -or
                ($_.tags -and ($_.tags -join ' ') -ilike "*$Interest*")
            } | Select-Object -First 1
            
            if ($matchedItem) {
                return @{
                    found = $true
                    item = $matchedItem
                    category = $matchedItem.category
                    tags = $matchedItem.tags
                    sbs_id = $matchedItem.id
                }
            }
        }
        catch {
            Write-Host "⚠️ Could not parse SBS items.json: $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
    
    # Fallback: Try to categorize interest using SBS taxonomy
    $category = $null
    $suggested_tags = @()
    
    # Check if interest matches known categories
    foreach ($cat_key in $SBS_TAXONOMY.CATEGORIES.Keys) {
        $cat_name = $SBS_TAXONOMY.CATEGORIES[$cat_key]
        if ($Interest -ilike "*$cat_name*" -or $Interest -ilike "*$cat_key*") {
            $category = $cat_key
            break
        }
    }
    
    # Check for style/color tags
    foreach ($tag in ($SBS_TAXONOMY.STYLE_TAGS + $SBS_TAXONOMY.COLOR_TAGS)) {
        if ($Interest -ilike "*$tag*") {
            $suggested_tags += $tag
        }
    }
    
    return @{
        found = $false
        suggested_category = $category
        suggested_tags = $suggested_tags
        raw_interest = $Interest
    }
}

function Invoke-RateLimitCheck {
    param([string]$ClientIP)
    
    $now = Get-Date
    $windowStart = $now.AddMinutes(-10)  # 10-minute window
    
    # Clean old entries
    $filtered_limits = $script:RATE_LIMITS.GetEnumerator() | Where-Object { 
        $_.Value.LastRequest -gt $windowStart 
    }
    
    $script:RATE_LIMITS = @{}
    foreach ($entry in $filtered_limits) {
        $script:RATE_LIMITS[$entry.Key] = $entry.Value
    }
    
    # Check current client
    if ($script:RATE_LIMITS.ContainsKey($ClientIP)) {
        $clientData = $script:RATE_LIMITS[$ClientIP]
        if ($clientData.RequestCount -ge 5) {  # Max 5 requests per 10 minutes
            return $false
        }
        $clientData.RequestCount++
        $clientData.LastRequest = $now
    } else {
        $script:RATE_LIMITS[$ClientIP] = @{
            RequestCount = 1
            FirstRequest = $now
            LastRequest = $now
        }
    }
    
    return $true
}

# Enhanced lead processing with SBS integration
function Invoke-LeadCapture {
    param([hashtable]$LeadData, [string]$ClientIP)
    
    # Rate limiting
    if (-not (Invoke-RateLimitCheck -ClientIP $ClientIP)) {
        return @{
            success = $false
            error = "Rate limit exceeded. Please wait before submitting another request."
            code = "RATE_LIMIT"
        }
    }
    
    # Required field validation
    $required_fields = @("name", "email", "consent")
    foreach ($field in $required_fields) {
        if ([string]::IsNullOrWhiteSpace($LeadData[$field]) -or $LeadData[$field] -eq $false) {
            return @{
                success = $false
                error = "Required field missing or invalid: $field"
                code = "VALIDATION_ERROR"
            }
        }
    }
    
    # Dublin-specific validation
    $validation = @{
        email = $LeadData.email -match '^[^@\s]+@[^@\s]+\.[^@\s]+$'
        phone = if ($LeadData.phone) { Test-IrishPhone $LeadData.phone } else { $true }
        address = if ($LeadData.address) { Test-DublinAddress $LeadData.address } else { $true }
    }
    
    if (-not $validation.email) {
        return @{
            success = $false
            error = "Please provide a valid email address"
            code = "INVALID_EMAIL"
        }
    }
    
    if ($LeadData.phone -and -not $validation.phone) {
        return @{
            success = $false
            error = "Please provide a valid Irish phone number (e.g., 085-123-4567)"
            code = "INVALID_PHONE"
        }
    }
    
    if ($LeadData.address -and -not $validation.address) {
        return @{
            success = $false
            error = "Please provide a Dublin address (we currently only serve Dublin area)"
            code = "INVALID_ADDRESS"
        }
    }
    
    # SBS item analysis
    $sbs_analysis = if ($LeadData.interest) { 
        Get-SBSItemByInterest -Interest $LeadData.interest 
    } else { 
        @{ found = $false } 
    }
    
    # Generate lead ID with SBS batch format
    $leadId = "LEAD-D$(Get-Date -Format 'MMddHHmm')-$(Get-Random -Minimum 1000 -Maximum 9999)"
    
    # Create enhanced lead record
    $leadRecord = @{
        id = $leadId
        timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffZ")
        personal = @{
            name = $LeadData.name
            email = $LeadData.email
            phone = $LeadData.phone
            address = $LeadData.address
        }
        interest = @{
            item = $LeadData.interest
            source = $LeadData.source
            sbs_analysis = $sbs_analysis
        }
        consent = @{
            marketing = $LeadData.consent
            timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffZ")
            ip_address = $ClientIP
        }
        validation = $validation
        metadata = @{
            user_agent = $LeadData.user_agent
            referrer = $LeadData.referrer
            session_id = $LeadData.session_id
            sbs_integration = "v2.0.0"
            taxonomy_match = $sbs_analysis.found
        }
    }
    
    # Save lead to SBS-integrated storage
    try {
        $leads_data = Get-Content $LEADS_FILE | ConvertFrom-Json
        $leads_data.leads += $leadRecord
        $leads_data | ConvertTo-Json -Depth 10 | Set-Content $LEADS_FILE
        
        # Also log to audit trail
        $audit_entry = @{
            timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffZ")
            action = "LEAD_CAPTURED"
            lead_id = $leadId
            client_ip = $ClientIP
            sbs_match = $sbs_analysis.found
        }
        
        if (Test-Path $AUDIT_FILE) {
            $audit_data = Get-Content $AUDIT_FILE | ConvertFrom-Json
        } else {
            $audit_data = @()
        }
        $audit_data += $audit_entry
        $audit_data | ConvertTo-Json -Depth 5 | Set-Content $AUDIT_FILE
        
        Write-Host "✅ Lead captured: $leadId (SBS Match: $($sbs_analysis.found))" -ForegroundColor Green
        
        return @{
            success = $true
            leadId = $leadId
            message = "Thank you! We'll be in touch soon about Dublin's latest streetwear drops."
            validation = $validation
            sbs_match = $sbs_analysis.found
            suggested_category = $sbs_analysis.suggested_category
            next_steps = @(
                "Check your email for exclusive Dublin drops",
                "Follow us for latest arrivals", 
                "Watch for WhatsApp updates (if phone provided)"
            )
        }
    }
    catch {
        Write-Host "❌ Error saving lead: $($_.Exception.Message)" -ForegroundColor Red
        return @{
            success = $false
            error = "Unable to save your information. Please try again."
            code = "STORAGE_ERROR"
        }
    }
}

# HTTP Server Setup
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")

try {
    $listener.Start()
    Write-Host ""
    Write-Host "================================================" -ForegroundColor Cyan
    Write-Host " 🚀 SBS DUBLIN LEADS API (Enhanced)" -ForegroundColor Cyan
    Write-Host "================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "📡 Server URL:        http://localhost:$Port" -ForegroundColor Green
    Write-Host "📊 SBS Integration:   Enabled" -ForegroundColor Green
    $cloudflare_status = if ($CLOUDFLARE_CONFIG.Count -gt 0) { 'Loaded' } else { 'Not Found' }
    $cloudflare_color = if ($CLOUDFLARE_CONFIG.Count -gt 0) { 'Green' } else { 'Yellow' }
    Write-Host "📦 Cloudflare Config: $cloudflare_status" -ForegroundColor $cloudflare_color
    Write-Host "📁 Data Storage:      $LEADS_FILE" -ForegroundColor Gray
    Write-Host ""
    Write-Host "🔗 Available Endpoints:" -ForegroundColor Yellow
    Write-Host "  POST /api/leads     - Capture Dublin leads with SBS taxonomy" -ForegroundColor White
    Write-Host "  GET  /api/health    - Server health check" -ForegroundColor White
    Write-Host "  GET  /api/taxonomy  - View SBS tag system" -ForegroundColor White
    Write-Host "  GET  /api/stats     - Lead capture statistics" -ForegroundColor White
    Write-Host ""
    Write-Host "🎯 Target Market:     Dublin men 13-30 (streetwear)" -ForegroundColor Cyan
    Write-Host "🏷️  SBS Categories:    $($SBS_TAXONOMY.CATEGORIES.Keys -join ', ')" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "⚡ Listening for requests... (Ctrl+C to stop)" -ForegroundColor Green
    Write-Host ""

    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        # CORS headers
        $response.Headers.Add("Access-Control-Allow-Origin", "*")
        $response.Headers.Add("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        $response.Headers.Add("Access-Control-Allow-Headers", "Content-Type, Authorization")
        
        $client_ip = $request.RemoteEndPoint.Address.ToString()
        $timestamp = Get-Date -Format "HH:mm:ss"
        
        try {
            if ($request.HttpMethod -eq "OPTIONS") {
                # Handle preflight requests
                $response.StatusCode = 200
                $response.Close()
                continue
            }
            
            $url = $request.Url.AbsolutePath.ToLower()
            Write-Host "[$timestamp] $($request.HttpMethod) $url from $client_ip" -ForegroundColor Gray
            
            switch ($url) {
                "/api/health" {
                    $health_data = @{
                        status = "healthy"
                        timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffZ")
                        version = "2.0.0"
                        integration = "SBS-TAXONOMY"
                        server = "Dublin Leads API"
                        uptime_seconds = ((Get-Date) - [DateTime]::Now.Date).TotalSeconds
                    }
                    
                    $json = $health_data | ConvertTo-Json -Depth 3
                    $buffer = [System.Text.Encoding]::UTF8.GetBytes($json)
                    $response.ContentType = "application/json"
                    $response.ContentLength64 = $buffer.Length
                    $response.OutputStream.Write($buffer, 0, $buffer.Length)
                    $response.StatusCode = 200
                }
                
                "/api/taxonomy" {
                    $taxonomy_data = @{
                        categories = $SBS_TAXONOMY.CATEGORIES
                        status_tags = $SBS_TAXONOMY.STATUS_TAGS
                        style_tags = $SBS_TAXONOMY.STYLE_TAGS
                        color_tags = $SBS_TAXONOMY.COLOR_TAGS
                        clothing_sizes = $SBS_TAXONOMY.CLOTHING_SIZES
                        shoe_sizes = $SBS_TAXONOMY.SHOE_SIZES
                        dublin_locations = $SBS_TAXONOMY.DUBLIN_LOCATIONS
                        version = "2025-09-26"
                        source = "TAG-TAXONOMY.md"
                    }
                    
                    $json = $taxonomy_data | ConvertTo-Json -Depth 4
                    $buffer = [System.Text.Encoding]::UTF8.GetBytes($json)
                    $response.ContentType = "application/json"
                    $response.ContentLength64 = $buffer.Length
                    $response.OutputStream.Write($buffer, 0, $buffer.Length)
                    $response.StatusCode = 200
                }
                
                "/api/stats" {
                    $stats_data = @{
                        total_leads = 0
                        sbs_matches = 0
                        dublin_addresses = 0
                        irish_phones = 0
                    }
                    
                    if (Test-Path $LEADS_FILE) {
                        $leads_data = Get-Content $LEADS_FILE | ConvertFrom-Json
                        $stats_data.total_leads = $leads_data.leads.Count
                        $stats_data.sbs_matches = ($leads_data.leads | Where-Object { $_.metadata.taxonomy_match -eq $true }).Count
                        $stats_data.dublin_addresses = ($leads_data.leads | Where-Object { $_.validation.address -eq $true }).Count
                        $stats_data.irish_phones = ($leads_data.leads | Where-Object { $_.validation.phone -eq $true }).Count
                    }
                    
                    $json = $stats_data | ConvertTo-Json -Depth 3
                    $buffer = [System.Text.Encoding]::UTF8.GetBytes($json)
                    $response.ContentType = "application/json"
                    $response.ContentLength64 = $buffer.Length
                    $response.OutputStream.Write($buffer, 0, $buffer.Length)
                    $response.StatusCode = 200
                }
                
                "/api/leads" {
                    if ($request.HttpMethod -eq "POST") {
                        $reader = New-Object System.IO.StreamReader($request.InputStream)
                        $body = $reader.ReadToEnd()
                        $reader.Close()
                        
                        try {
                            $lead_data = $body | ConvertFrom-Json -AsHashtable
                            $result = Invoke-LeadCapture -LeadData $lead_data -ClientIP $client_ip
                            
                            $json = $result | ConvertTo-Json -Depth 5
                            $buffer = [System.Text.Encoding]::UTF8.GetBytes($json)
                            $response.ContentType = "application/json"
                            $response.ContentLength64 = $buffer.Length
                            $response.OutputStream.Write($buffer, 0, $buffer.Length)
                            $response.StatusCode = if ($result.success) { 200 } else { 400 }
                        }
                        catch {
                            $error_data = @{
                                success = $false
                                error = "Invalid request format"
                                code = "JSON_PARSE_ERROR"
                            }
                            $json = $error_data | ConvertTo-Json
                            $buffer = [System.Text.Encoding]::UTF8.GetBytes($json)
                            $response.ContentType = "application/json"
                            $response.ContentLength64 = $buffer.Length
                            $response.OutputStream.Write($buffer, 0, $buffer.Length)
                            $response.StatusCode = 400
                        }
                    } else {
                        $response.StatusCode = 405  # Method not allowed
                    }
                }
                
                default {
                    $response.StatusCode = 404
                }
            }
        }
        catch {
            Write-Host "❌ Request error: $($_.Exception.Message)" -ForegroundColor Red
            $response.StatusCode = 500
        }
        finally {
            $response.Close()
        }
    }
}
catch {
    Write-Host "❌ Server error: $($_.Exception.Message)" -ForegroundColor Red
}
finally {
    if ($listener.IsListening) {
        $listener.Stop()
    }
    Write-Host ""
    Write-Host "🛑 SBS Dublin Leads API stopped" -ForegroundColor Yellow
}