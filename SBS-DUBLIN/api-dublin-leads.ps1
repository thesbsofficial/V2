# SBS Dublin API Server - Lead Capture Backend
# Provides lightweight quick-contact lead capture with Irish validation

param([string]$Port = "9600")

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "[INFO] SBS DUBLIN API SERVER STARTING..." -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Dublin configuration
$DublinConfig = @{
    DeliveryZones = @(
        "Dublin 1", "Dublin 2", "Dublin 3", "Dublin 4", "Dublin 6", "Dublin 6W",
        "Dublin 7", "Dublin 8", "Dublin 9", "Dublin 10", "Dublin 11", "Dublin 12",
        "Dublin 13", "Dublin 14", "Dublin 15", "Dublin 16", "Dublin 18", "Dublin 20",
    "Dublin 22", "Dublin 24", "Dun Laoghaire", "Blackrock", "Dalkey", "Killiney"
    )
}

$PostcodeLookup = @{
    "D01" = "Dublin 1"
    "D02" = "Dublin 2"
    "D03" = "Dublin 3"
    "D04" = "Dublin 4"
    "D05" = "Dublin 5"
    "D06" = "Dublin 6"
    "D06W" = "Dublin 6W"
    "D07" = "Dublin 7"
    "D08" = "Dublin 8"
    "D09" = "Dublin 9"
    "D10" = "Dublin 10"
    "D11" = "Dublin 11"
    "D12" = "Dublin 12"
    "D13" = "Dublin 13"
    "D14" = "Dublin 14"
    "D15" = "Dublin 15"
    "D16" = "Dublin 16"
    "D17" = "Dublin 17"
    "D18" = "Dublin 18"
    "D20" = "Dublin 20"
    "D22" = "Dublin 22"
    "D24" = "Dublin 24"
    "A94" = "Blackrock"
    "A96" = "Dun Laoghaire"
    "K36" = "Swords"
    "K78" = "Lucan"
}

# Data storage setup
$DataDir = "..\data"
if (-not (Test-Path $DataDir)) {
    New-Item -ItemType Directory -Path $DataDir | Out-Null
}

$LeadsFile = Join-Path $DataDir "dublin-leads.json"
if (-not (Test-Path $LeadsFile)) {
    @{ value = @(); count = 0 } | ConvertTo-Json | Set-Content $LeadsFile -Encoding UTF8
}

function Normalize-IrishPhone {
    param([string]$Phone)

    if ([string]::IsNullOrWhiteSpace($Phone)) { return $null }

    $digits = $Phone -replace '[^0-9]', ''
    if (-not $digits) { return $null }

    if ($digits.StartsWith('353')) {
        $digits = $digits.Substring(3)
    }

    if ($digits.StartsWith('0')) {
        $digits = $digits.Substring(1)
    }

    if ($digits.Length -lt 7) { return $null }

    $areaLength = if ($digits.StartsWith('8')) { 2 } elseif ($digits.StartsWith('1')) { 1 } else { 2 }
    if ($digits.Length -le $areaLength + 4) { return $null }

    $area = $digits.Substring(0, $areaLength)
    $remainder = $digits.Substring($areaLength)

    if ($remainder.Length -lt 6) { return $null }

    $middle = $remainder.Substring(0, 3)
    $last = $remainder.Substring(3)

    return "+353 $area $middle $last"
}

function Test-IrishPhone {
    param([string]$Phone)

    $normalized = Normalize-IrishPhone -Phone $Phone
    return -not [string]::IsNullOrWhiteSpace($normalized)
}

function Test-DublinAddress {
    param(
        [string]$Address,
        [string]$Postcode
    )

    if (-not [string]::IsNullOrWhiteSpace($Postcode)) {
        $upper = $Postcode.Trim().ToUpper()
        $match = $PostcodeLookup.Keys | Where-Object { $upper.StartsWith($_) } | Select-Object -First 1
        if ($match) { return $true }
    }

    if ([string]::IsNullOrWhiteSpace($Address)) { return $false }

    $keywords = @(
    "dublin", "dun laoghaire", "blackrock", "dalkey", "killiney", "rathmines",
        "ranelagh", "ballsbridge", "donnybrook", "sandymount", "ringsend", "irishtown",
        "ballybough", "drumcondra", "glasnevin", "cabra", "phibsborough", "stoneybatter",
        "smithfield", "temple bar", "grafton", "stephens green", "merrion", "fitzwilliam",
        "leeson", "baggot", "mount street"
    )

    $lower = $Address.ToLower()
    return ($keywords | Where-Object { $lower.Contains($_) } | Measure-Object).Count -gt 0
}

function Resolve-DublinZone {
    param(
        [string]$Postcode,
        [string]$Address
    )

    if (-not [string]::IsNullOrWhiteSpace($Postcode)) {
        $upper = $Postcode.Trim().ToUpper()
        $match = $PostcodeLookup.GetEnumerator() | Where-Object { $upper.StartsWith($_.Key) } | Select-Object -First 1
        if ($match) { return $match.Value }
    }

    if (-not [string]::IsNullOrWhiteSpace($Address)) {
        $match = $DublinConfig.DeliveryZones | Where-Object { $Address.ToLower().Contains($_.ToLower()) } | Select-Object -First 1
        if ($match) { return $match }
    }

    return "Greater Dublin Area"
}

function New-DublinLead {
    param(
        [string]$Name,
        [string]$Email,
        [string]$Phone,
        [string]$PhoneDisplay,
        [string]$Instagram,
        [string]$PreferredContact,
        [string]$Address,
        [string]$Postcode,
        [string]$Interest,
        [string]$SelectedItem,
        [bool]$Consent,
        [string]$Source = "dublin-showcase"
    )

    $errors = @()
    $normalizedPhone = $null

    if ([string]::IsNullOrWhiteSpace($Name)) {
        $errors += "Name is required"
    }

    if (-not [string]::IsNullOrWhiteSpace($Email) -and $Email -notmatch '^[^@]+@[^@]+\.[^@]+$') {
        $errors += "Email must be valid if provided"
    }

    if (-not [string]::IsNullOrWhiteSpace($Phone)) {
        $normalizedPhone = Normalize-IrishPhone -Phone $Phone
        if (-not $normalizedPhone) {
            $errors += "Irish phone number required in +353 format"
        }
    }

    if (-not $normalizedPhone -and [string]::IsNullOrWhiteSpace($Instagram)) {
        $errors += "Phone or Instagram/Snap contact is required"
    }

    if (-not (Test-DublinAddress -Address $Address -Postcode $Postcode)) {
        $errors += "Dublin address or postcode required"
    }

    if (-not $Consent) {
        $errors += "Consent is required"
    }

    if ($errors.Count -gt 0) {
        return @{ success = $false; errors = $errors }
    }

    $leadId = "DUB" + (Get-Date -Format "yyyyMMdd") + "-" + [Guid]::NewGuid().ToString().Substring(0, 8).ToUpper()
    $normalizedInstagram = if ([string]::IsNullOrWhiteSpace($Instagram)) { $null } elseif ($Instagram.StartsWith('@')) { $Instagram } else { "@$Instagram" }
    $cleanPostcode = if ([string]::IsNullOrWhiteSpace($Postcode)) { $null } else { $Postcode.Trim().ToUpper() }
    $finalPreferredContact = if (-not [string]::IsNullOrWhiteSpace($PreferredContact)) {
        $PreferredContact
    } elseif ($normalizedPhone) {
        "phone"
    } elseif ($normalizedInstagram) {
        "instagram"
    } else {
        "unspecified"
    }

    $zone = Resolve-DublinZone -Postcode $cleanPostcode -Address $Address

    $priority = "normal"
    if (-not [string]::IsNullOrWhiteSpace($SelectedItem)) {
        $priority = "high"
    } elseif ($Interest -match '(limited|featured|exclusive)') {
        $priority = "high"
    }

    $interestValue = if ([string]::IsNullOrWhiteSpace($Interest)) { "" } else { $Interest }

    $lead = @{
        id = $leadId
        name = $Name.Trim()
        email = if ([string]::IsNullOrWhiteSpace($Email)) { $null } else { $Email.Trim().ToLower() }
        phone = $normalizedPhone
        phoneDisplay = if ([string]::IsNullOrWhiteSpace($PhoneDisplay)) { $null } else { $PhoneDisplay.Trim() }
        instagram = $normalizedInstagram
        address = if ([string]::IsNullOrWhiteSpace($Address)) { $null } else { $Address.Trim() }
        postcode = $cleanPostcode
        interest = $interestValue.Trim()
        selectedItem = $SelectedItem
        consent = $Consent
        source = $Source
        preferredContact = $finalPreferredContact
        status = "new"
        priority = $priority
        createdAt = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss.fffzzz")
        dublinZone = $zone
        followUpDue = (Get-Date).AddHours(24).ToString("yyyy-MM-ddTHH:mm:ss.fffzzz")
    }

    try {
        $existing = Get-Content $LeadsFile -Raw | ConvertFrom-Json
        $existing.value += $lead
        $existing.count = $existing.value.Count
        $existing | ConvertTo-Json -Depth 10 | Set-Content $LeadsFile -Encoding UTF8

        $contactSummary = if ($normalizedPhone) { $normalizedPhone } elseif ($normalizedInstagram) { $normalizedInstagram } else { 'contact pending' }
    Write-Host "[OK] New Dublin lead: $leadId - $Name via $finalPreferredContact ($contactSummary)" -ForegroundColor Green

        return @{ success = $true; leadId = $leadId; lead = $lead }
    }
    catch {
    Write-Host "[ERROR] Failed to save lead: $($_.Exception.Message)" -ForegroundColor Red
        return @{ success = $false; error = "Failed to save lead" }
    }
}

try {
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://localhost:$Port/")
    $listener.Start()
}
catch {
    Write-Host "[ERROR] Failed to start Dublin API server: $($_.Exception.Message)" -ForegroundColor Red
    return
}

Write-Host "[READY] Dublin API Server running on localhost:$Port" -ForegroundColor Green
Write-Host "[INFO] Endpoints available:" -ForegroundColor Yellow
Write-Host "   POST /api/leads - Submit Dublin lead" -ForegroundColor White
Write-Host "   GET  /api/leads - List Dublin leads" -ForegroundColor White
Write-Host "   GET  /api/health - Server health check" -ForegroundColor White
Write-Host "   GET  /api/zones - Dublin delivery zones" -ForegroundColor White
Write-Host ""
Write-Host "[INFO] Dublin Business Features:" -ForegroundColor Cyan
Write-Host "   [OK] Irish phone validation (+353)" -ForegroundColor Green
Write-Host "   [OK] Dublin address validation" -ForegroundColor Green
Write-Host "   [OK] Delivery zone detection" -ForegroundColor Green
Write-Host "   [OK] Priority lead classification" -ForegroundColor Green
Write-Host "   [OK] 24-hour follow-up scheduling" -ForegroundColor Green
Write-Host ""

while ($listener.IsListening) {
    $response = $null

    try {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        $response.Headers.Add("Access-Control-Allow-Origin", "*")
        $response.Headers.Add("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        $response.Headers.Add("Access-Control-Allow-Headers", "Content-Type")

        $path = $request.Url.AbsolutePath
        $method = $request.HttpMethod

    Write-Host "[REQUEST] $method $path" -ForegroundColor Gray

        if ($method -eq "OPTIONS") {
            $response.StatusCode = 200
            $response.Close()
            continue
        }

        switch -Regex ($path) {
            "^/api/health$" {
                $health = @{
                    status = "healthy"
                    service = "Dublin API"
                    version = "1.1"
                    uptimeMinutes = [math]::Round(((Get-Date) - (Get-Process -Id $PID).StartTime).TotalMinutes, 2)
                    leadsCount = (Get-Content $LeadsFile | ConvertFrom-Json).count
                    dublinZones = $DublinConfig.DeliveryZones.Count
                }

                $payload = $health | ConvertTo-Json
                $response.StatusCode = 200
                $response.ContentType = "application/json"
            }

            "^/api/zones$" {
                $zones = @{
                    zones = $DublinConfig.DeliveryZones
                    count = $DublinConfig.DeliveryZones.Count
                    coverage = "Greater Dublin Area"
                }

                $payload = $zones | ConvertTo-Json
                $response.StatusCode = 200
                $response.ContentType = "application/json"
            }

            "^/api/leads$" {
                if ($method -eq "POST") {
                    $reader = New-Object System.IO.StreamReader($request.InputStream)
                    $body = $reader.ReadToEnd()
                    $reader.Close()

                    $leadData = $body | ConvertFrom-Json

                    $leadParams = @{
                        Name = $leadData.name
                        Email = $leadData.email
                        Phone = $leadData.phone
                        PhoneDisplay = $leadData.phoneDisplay
                        Instagram = $leadData.instagram
                        PreferredContact = $leadData.preferredContact
                        Address = $leadData.address
                        Postcode = $leadData.postcode
                        Interest = $leadData.interest
                        SelectedItem = $leadData.selectedItem
                        Consent = $leadData.consent
                        Source = if ($leadData.source) { $leadData.source } else { "dublin-showcase" }
                    }

                    $result = New-DublinLead @leadParams
                    $payload = $result | ConvertTo-Json -Depth 6
                    $response.StatusCode = if ($result.success) { 201 } else { 400 }
                    $response.ContentType = "application/json"
                }
                elseif ($method -eq "GET") {
                    $leads = Get-Content $LeadsFile | ConvertFrom-Json
                    $payload = $leads | ConvertTo-Json -Depth 10
                    $response.StatusCode = 200
                    $response.ContentType = "application/json"
                }
                else {
                    $payload = @{ error = "Method not allowed" } | ConvertTo-Json
                    $response.StatusCode = 405
                    $response.ContentType = "application/json"
                }
            }

            default {
                $payload = @{ error = "Endpoint not found"; path = $path } | ConvertTo-Json
                $response.StatusCode = 404
                $response.ContentType = "application/json"
            }
        }

        if ($payload) {
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($payload)
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        }
    }
    catch {
    Write-Host "[ERROR] Error processing request: $($_.Exception.Message)" -ForegroundColor Red

        if ($response) {
            $response.StatusCode = 500
            $error = @{ error = "Internal server error" } | ConvertTo-Json
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($error)
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        }
    }
    finally {
        if ($response) {
            $response.Close()
        }
    }
}

if ($listener) {
    $listener.Stop()
    Write-Host "[STOP] Dublin API server stopped" -ForegroundColor Yellow
}

