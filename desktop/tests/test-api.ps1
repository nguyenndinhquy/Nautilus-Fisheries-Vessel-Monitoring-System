# Test Backend API Connection
Write-Host "Testing backend API at http://localhost:4000..." -ForegroundColor Cyan

try {
    $response = Invoke-RestMethod -Uri "http://localhost:4000/api/vessels" -Method GET
    Write-Host "SUCCESS: API is responding!" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Cannot connect to API" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Yellow
}
