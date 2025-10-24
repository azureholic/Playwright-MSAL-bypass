# PowerShell script to run Playwright tests

Write-Host "Playwright Test Runner" -ForegroundColor Cyan
Write-Host "=====================" -ForegroundColor Cyan
Write-Host ""

# Check if node_modules exists
if (-not (Test-Path "node_modules")) {
    Write-Host "Installing dependencies..." -ForegroundColor Yellow
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Failed to install dependencies" -ForegroundColor Red
        exit 1
    }
    Write-Host ""
}

# Check if Playwright browsers are installed
$playwrightCache = "$env:USERPROFILE\AppData\Local\ms-playwright"
if (-not (Test-Path $playwrightCache)) {
    Write-Host "Installing Playwright browsers..." -ForegroundColor Yellow
    npx playwright install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Failed to install Playwright browsers" -ForegroundColor Red
        exit 1
    }
    Write-Host ""
}

# Get access token from Azure CLI
Write-Host "Getting access token from Azure CLI..." -ForegroundColor Yellow
try {
    $tokenJson = az account get-access-token --resource api://pwtest.azureholic.com 2>&1
    if ($LASTEXITCODE -eq 0) {
        $tokenObject = $tokenJson | ConvertFrom-Json
        $env:TEST_ID_TOKEN = $tokenObject.accessToken
        Write-Host "Access token retrieved successfully" -ForegroundColor Green
        Write-Host ""
    } else {
        Write-Host "WARNING: Failed to get access token from Azure CLI" -ForegroundColor Yellow
        Write-Host "Make sure you are logged in: az login" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Continuing without token (tests may be skipped)..." -ForegroundColor Yellow
        Write-Host ""
    }
} catch {
    Write-Host "WARNING: Azure CLI not found or error occurred" -ForegroundColor Yellow
    Write-Host "Install Azure CLI from: https://aka.ms/installazurecliwindows" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Continuing without token (tests may be skipped)..." -ForegroundColor Yellow
    Write-Host ""
}

# Run the tests
Write-Host "Running Playwright tests..." -ForegroundColor Green
Write-Host ""

npx playwright test

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "Tests completed successfully!" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "Tests failed!" -ForegroundColor Red
    exit 1
}
