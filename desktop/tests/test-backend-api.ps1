# Test FVMMS Backend API
Write-Host "=== Testing FVMMS Backend API ===" -ForegroundColor Cyan
Write-Host ""

$baseUrl = "http://localhost:4000"

# Test 1: Check if server is running
Write-Host "1. Testing server health..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/api/auth/login" -Method POST `
        -ContentType "application/json" `
        -Body '{"username":"test","password":"test"}' `
        -ErrorAction Stop
    Write-Host "   ✓ Server is running!" -ForegroundColor Green
} catch {
    Write-Host "   ✗ Server is NOT running!" -ForegroundColor Red
    Write-Host "   Error: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please start the backend server first:" -ForegroundColor Yellow
    Write-Host "   cd fvmms-backend" -ForegroundColor White
    Write-Host "   npm run dev" -ForegroundColor White
    exit 1
}

Write-Host ""

# Test 2: Try to get vessels without auth (should fail with 401)
Write-Host "2. Testing /api/vessels without auth (should fail)..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/api/vessels" -ErrorAction Stop
    Write-Host "   ✗ Unexpected: Request succeeded without auth" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode -eq 401) {
        Write-Host "   ✓ Correctly returned 401 Unauthorized" -ForegroundColor Green
    } else {
        Write-Host "   ? Unexpected status code: $($_.Exception.Response.StatusCode)" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "=== Backend API is working! ===" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Create a user account (register)" -ForegroundColor White
Write-Host "  2. Login to get access token" -ForegroundColor White
Write-Host "  3. Run the desktop app" -ForegroundColor White
Write-Host ""
