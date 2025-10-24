import { test, expect } from '@playwright/test';

test.describe('MSAL Authentication', () => {
  test('should display welcome message with bypassed MSAL auth', async ({ page }) => {
    // Get token from environment variable
    const token = process.env.TEST_ID_TOKEN;
    
    if (!token) {
      test.skip();
    }

    // Inject MSAL token into sessionStorage before page loads
    await page.addInitScript((idToken) => {
      const clientId = 'YOUR_CLIENT_ID_HERE';
      const tenantId = 'YOUR_TENANT_ID_HERE';
      
      // Decode the JWT token to extract real user info
      let username = '';
      let name = '';
      let localAccountId = '';
      
      try {
        const payload = JSON.parse(atob(idToken.split('.')[1]));
        username = payload.preferred_username || payload.upn || payload.email || 'unknown@example.com';
        name = payload.name || 'Unknown User';
        localAccountId = payload.oid || payload.sub || '00000000-0000-0000-0000-000000000000';
      } catch (e) {
        console.error('Failed to decode JWT token:', e);
        throw new Error('Invalid token format');
      }

      const homeAccountId = `${localAccountId}.${tenantId}`;
      
      // Create account object with real user data from Azure CLI token
      const accountData = {
        homeAccountId: homeAccountId,
        environment: 'login.microsoftonline.com',
        tenantId: tenantId,
        username: username,
        localAccountId: localAccountId,
        name: name,
        authorityType: 'MSSTS'
      };

      // Create the cache key format that MSAL uses
      const cacheKey = `${clientId}.${tenantId}-login.microsoftonline.com-${tenantId}`;
      
      // Store the account
      window.sessionStorage.setItem(
        `${homeAccountId}-login.microsoftonline.com-${tenantId}`,
        JSON.stringify(accountData)
      );

      // Store ID token credential
      window.sessionStorage.setItem(
        `${homeAccountId}-login.microsoftonline.com-idtoken-${clientId}-${tenantId}---`,
        JSON.stringify({
          credentialType: 'IdToken',
          homeAccountId: homeAccountId,
          environment: 'login.microsoftonline.com',
          clientId: clientId,
          secret: idToken,
          realm: tenantId
        })
      );

      // Store access token credential
      const expiresOn = Math.floor(Date.now() / 1000) + 3600;
      window.sessionStorage.setItem(
        `${homeAccountId}-login.microsoftonline.com-accesstoken-${clientId}-${tenantId}-user.read--`,
        JSON.stringify({
          credentialType: 'AccessToken',
          homeAccountId: homeAccountId,
          environment: 'login.microsoftonline.com',
          clientId: clientId,
          secret: idToken,
          realm: tenantId,
          target: 'User.Read',
          cachedAt: Math.floor(Date.now() / 1000).toString(),
          expiresOn: expiresOn.toString(),
          extendedExpiresOn: (expiresOn + 3600).toString()
        })
      );

      // Store active account info
      window.sessionStorage.setItem(
        `${clientId}.${tenantId}-login.microsoftonline.com-${tenantId}-ActiveAccountFilter`,
        JSON.stringify({
          homeAccountId: homeAccountId,
          localAccountId: localAccountId,
          username: username,
          environment: 'login.microsoftonline.com',
          realm: tenantId
        })
      );
    }, token);

    // Navigate to the application
    await page.goto('http://localhost:8080');

    // Add debugging to see what's in sessionStorage
    const storageContents = await page.evaluate(() => {
      const storage: Record<string, string> = {};
      for (let i = 0; i < window.sessionStorage.length; i++) {
        const key = window.sessionStorage.key(i);
        if (key) {
          storage[key] = window.sessionStorage.getItem(key) || '';
        }
      }
      return storage;
    });
    console.log('SessionStorage contents:', JSON.stringify(storageContents, null, 2));

    // Check what accounts MSAL sees
    const msalAccounts = await page.evaluate(async () => {
      // Wait a bit for MSAL to initialize
      await new Promise(resolve => setTimeout(resolve, 1000));
      return window.sessionStorage.length;
    });
    console.log('SessionStorage item count:', msalAccounts);

    // Wait for welcome view to be visible
    await expect(page.locator('#welcomeView')).toBeVisible({ timeout: 10000 });

    // Verify the welcome message contains "Welcome"
    const welcomeMessage = page.locator('#welcomeMessage');
    await expect(welcomeMessage).toBeVisible();
    await expect(welcomeMessage).toContainText('Welcome');

    // Get and log the full welcome message content
    const welcomeText = await welcomeMessage.textContent();
    console.log(`Welcome message content: "${welcomeText}"`);

    // Additional verification: check that login view is hidden
    await expect(page.locator('#loginView')).toBeHidden();
  });

  test('should have welcome message div present', async ({ page }) => {
    // Navigate to the application
    await page.goto('http://localhost:8080');

    // Verify the welcome message div exists (even if hidden)
    const welcomeMessage = page.locator('#welcomeMessage');
    await expect(welcomeMessage).toBeAttached();
  });
});
