# ============================================================
# n8n Lead Capture — PowerShell Test Suite
# ============================================================
# Usage: 
#   1. Update $WebhookUrl with your n8n webhook URL
#   2. In n8n, click "Listen for test event" on the Webhook node
#   3. Run: .\powershell-tests.ps1

$WebhookUrl = "https://your-n8n.com/webhook/new-lead"

Write-Host "`n=========================================" -ForegroundColor Cyan
Write-Host "  n8n Lead Capture - Test Suite" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

# --- Test 1: Valid lead from Germany ---
Write-Host "`n[Test 1] Valid German lead" -ForegroundColor Green
$body = @{
    name    = "Max Mustermann"
    email   = "max@berlin-tech.de"
    company = "Berlin Tech GmbH"
    phone   = "+49 30 12345678"
    source  = "Website"
    message = "Interested in enterprise plan"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri $WebhookUrl -Method POST -Body $body -ContentType "application/json"
    Write-Host "Response:" -ForegroundColor White
    $response | ConvertTo-Json
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

# --- Test 2: Duplicate (same email) ---
Write-Host "`n[Test 2] Duplicate submission (should update, not duplicate)" -ForegroundColor Yellow
$body = @{
    name    = "Max Mustermann"
    email   = "max@berlin-tech.de"
    message = "Following up on my previous inquiry"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri $WebhookUrl -Method POST -Body $body -ContentType "application/json"
    Write-Host "Response:" -ForegroundColor White
    $response | ConvertTo-Json
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

# --- Test 3: New lead from LinkedIn ---
Write-Host "`n[Test 3] New lead from LinkedIn" -ForegroundColor Green
$body = @{
    name    = "Sara Hosseini"
    email   = "sara@munich-startup.de"
    company = "Munich Startup GmbH"
    phone   = "+49 89 98765432"
    source  = "LinkedIn"
    message = "Saw your post about workflow automation"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri $WebhookUrl -Method POST -Body $body -ContentType "application/json"
    Write-Host "Response:" -ForegroundColor White
    $response | ConvertTo-Json
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

# --- Test 4: Invalid email (should return 400) ---
Write-Host "`n[Test 4] Invalid email (should fail with 400)" -ForegroundColor Red
$body = @{
    name  = "Bad Test"
    email = "not-an-email"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri $WebhookUrl -Method POST -Body $body -ContentType "application/json"
    Write-Host "Unexpected success:" -ForegroundColor Yellow
    $response | ConvertTo-Json
}
catch {
    Write-Host "Expected error (validation failed): $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host "`n=========================================" -ForegroundColor Cyan
Write-Host "  Tests complete." -ForegroundColor Cyan
Write-Host "  Check Airtable, Slack, and Gmail." -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
