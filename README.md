# MSAL Authentication Single Page App

A simple single-page application demonstrating Microsoft Authentication Library (MSAL) authentication with automated testing capabilities.

## Quick Start

### 1. Azure AD App Registration
1. Go to [Azure Portal](https://portal.azure.com) → Azure Active Directory → App registrations
2. Create new registration:
   - **Name**: Your app name
   - **Account types**: Accounts in any organizational directory and personal Microsoft accounts
   - **Redirect URI**: `http://localhost:8080`
3. After registration:
   - Copy the **Application (client) ID** and **Directory (tenant) ID**
   - Go to Authentication → Enable "Access tokens" and "ID tokens" under Implicit grant
   - Add `http://localhost:8080` as a Single-page application redirect URI

### 2. Configure Application
Update `index.html` and replace:
- `YOUR_CLIENT_ID_HERE` with your Application (client) ID
- `YOUR_TENANT_ID_HERE` with your Directory (tenant) ID

### 3. Run & Test
```powershell
# Start the web server
.\run-server.ps1

# Run tests (requires service principal setup - see below)
.\run-tests.ps1
```

Visit `http://localhost:8080`, click "Sign In", and authenticate with your Microsoft account.

## Running Tests

### Local Development (Using Your Azure CLI Credentials)
If you're already logged into Azure CLI, you can run tests directly:

```powershell
# Make sure you're logged in to Azure CLI
az login

# Run tests (uses your current Azure CLI session)
.\run-tests.ps1
```

### CI/CD Pipeline Setup (Service Principal Required)
For automated CI/CD pipelines where interactive login isn't possible, create a service principal:

#### 1. Create Service Principal
```powershell
# Create app registration (copy the 'appId' from the output)
az ad app create --display-name "MSAL-Test-Runner" --sign-in-audience "AzureADMyOrg"

# Use the appId from above output to create service principal
az ad sp create --id <APP_ID_FROM_PREVIOUS_COMMAND>

# Generate client secret (save securely!)
az ad app credential reset --id <APP_ID_FROM_PREVIOUS_COMMAND> --append

# Grant User.Read permission and admin consent
az ad app permission add --id <APP_ID_FROM_PREVIOUS_COMMAND> --api 00000003-0000-0000-c000-000000000000 --api-permissions e1fe6dd8-ba31-4d61-89e7-88639da4683d=Scope
az ad app permission admin-consent --id <APP_ID_FROM_PREVIOUS_COMMAND>
```

#### 2. Update Test Configuration
Update `tests/auth.spec.ts` with your service principal credentials:
- `YOUR_CLIENT_ID_HERE` → Your service principal client ID
- `YOUR_TENANT_ID_HERE` → Your tenant ID

#### 3. Run in CI/CD Pipeline
```powershell
# Login with service principal (for CI/CD only)
.\login-service-principal.ps1 -ClientId "YOUR_CLIENT_ID" -ClientSecret "YOUR_CLIENT_SECRET" -TenantId "YOUR_TENANT_ID"

# Run Playwright tests
.\run-tests.ps1
```

## Features

- MSAL.js 2.x popup authentication
- Displays username from the authentication token
- Clean, modern UI
- Sign out functionality
- Session storage (sessionStorage)

## Notes

- The app uses popup mode for authentication (alternatively, you can modify it to use redirect mode)
- Session is persisted in sessionStorage
- Requests the "User.Read" scope by default
