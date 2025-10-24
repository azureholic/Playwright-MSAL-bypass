param(
    [Parameter(Mandatory = $true)]
    [string]$ClientId,

    [Parameter(Mandatory = $true)]
    [string]$ClientSecret,

    [Parameter(Mandatory = $true)]
    [string]$TenantId
)

Write-Host "Logging in as service principal..." -ForegroundColor Cyan

$loginArgs = @(
    "login",
    "--service-principal",
    "--username", $ClientId,
    "--password", $ClientSecret,
    "--tenant", $TenantId,
    "--allow-no-subscriptions"
)

$azPath = Get-Command az -ErrorAction SilentlyContinue
if (-not $azPath) {
    throw "Azure CLI (az) is not installed or not available in PATH."
}

$process = Start-Process -FilePath $azPath.Source -ArgumentList $loginArgs -NoNewWindow -Wait -PassThru

if ($process.ExitCode -ne 0) {
    throw "az login failed with exit code $($process.ExitCode)."
}

Write-Host "Service principal login succeeded." -ForegroundColor Green
