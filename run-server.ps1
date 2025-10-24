# Simple PowerShell script to run a local web server
# This script tries multiple methods to start a web server

$port = 8080
$url = "http://localhost:$port"

Write-Host "Starting web server on $url..." -ForegroundColor Green
Write-Host ""

# Try Python first
if (Get-Command python -ErrorAction SilentlyContinue) {
    Write-Host "Using Python to serve files..." -ForegroundColor Cyan
    Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
    Write-Host ""
    Start-Process $url
    python -m http.server $port
}
# Try Python3
elseif (Get-Command python3 -ErrorAction SilentlyContinue) {
    Write-Host "Using Python3 to serve files..." -ForegroundColor Cyan
    Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
    Write-Host ""
    Start-Process $url
    python3 -m http.server $port
}
# Try Node.js http-server
elseif (Get-Command npx -ErrorAction SilentlyContinue) {
    Write-Host "Using Node.js http-server..." -ForegroundColor Cyan
    Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
    Write-Host ""
    Start-Process $url
    npx http-server -p $port
}
# Try PHP
elseif (Get-Command php -ErrorAction SilentlyContinue) {
    Write-Host "Using PHP built-in server..." -ForegroundColor Cyan
    Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
    Write-Host ""
    Start-Process $url
    php -S localhost:$port
}
else {
    Write-Host "ERROR: No web server found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install one of the following:" -ForegroundColor Yellow
    Write-Host "  - Python: https://www.python.org/downloads/"
    Write-Host "  - Node.js: https://nodejs.org/"
    Write-Host "  - PHP: https://www.php.net/downloads"
    Write-Host ""
    pause
}
