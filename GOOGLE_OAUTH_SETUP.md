# Google OAuth Setup Guide for Samal Ferry Admin Panel

## Problem: Error 400 - redirect_uri_mismatch

This error means the redirect URI in your code doesn't match what's registered in Google Cloud Console.

**Solution**: Follow these steps carefully.

---

## Step 1: Create a Google Cloud Project

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Click **"Select a Project"** → **"New Project"**
3. Name it: `Samal Ferry Admin`
4. Click **Create**

---

## Step 2: Enable Google+ API

1. In Google Cloud Console, search for **"Google+ API"**
2. Click **"Enable"**
3. Wait for it to finish enabling

---

## Step 3: Create OAuth 2.0 Credentials

1. Go to **Credentials** (left sidebar)
2. Click **"+ Create Credentials"** → **"OAuth client ID"**
3. If prompted, configure the **OAuth consent screen** first:
   - Choose **External** user type
   - Fill in:
     - **App name**: Samal Ferry Admin
     - **User support email**: Your email
     - **Developer contact**: Your email
   - Skip optional fields
   - Click **Save and Continue**
   - Skip scopes, click **Save and Continue**
   - Review and click **Back to Dashboard**

4. Now create OAuth credentials:
   - Click **"+ Create Credentials"** → **"OAuth client ID"**
   - **Application type**: Web application
   - **Name**: Samal Ferry Web App
   - Under **Authorized redirect URIs**, add these URLs:

```
http://localhost:5000/
http://localhost:5000
http://localhost:3000/
https://bwdhxydqqzlvnmyjsklj.supabase.co/auth/v1/callback
```

5. Click **Create**
6. A modal will show your credentials. **Copy these values** (we'll use them next):
   - **Client ID**
   - **Client Secret**

---

## Step 4: Add Google OAuth to Supabase

⚠️ **IMPORTANT: This requires your Supabase account access**

1. Go to [Supabase Dashboard](https://app.supabase.com/)
2. Select your project: `Samal Island Ferry System`
3. Go to **Authentication** → **Providers**
4. Find **Google** and click to expand
5. Enable the provider: Toggle **Enabled**
6. Paste in:
   - **Client ID**: (from Google Cloud Console)
   - **Client Secret**: (from Google Cloud Console)
7. Click **Save**

---

## Step 5: Update Your App Code (Already Done ✅)

The login_page.dart has been updated to use:

```dart
redirectTo: 'http://localhost:5000/', // Web app redirect URL
```

✅ No changes needed - already fixed!

---

## Step 6: Test Your App

### Run the Flutter App:

```bash
cd c:\Users\User\Desktop\samal_ferry_system
flutter run -d chrome
```

The app will open at `http://localhost:5000/` (or similar port)

### Test Google Login:

1. Click **"Sign in with Google"** button
2. You'll be redirected to Google login
3. Sign in with your Google account
4. You should be redirected back to the app's Dashboard
5. ✅ Success!

---

## Common Issues & Solutions

### Issue: Still getting "Error 400: redirect_uri_mismatch"

**Solution**: Make sure you added ALL these redirect URIs in Google Cloud Console:

- `http://localhost:5000/`
- `http://localhost:5000`
- `http://localhost:3000/`
- `https://bwdhxydqqzlvnmyjsklj.supabase.co/auth/v1/callback`

Wait 5-10 minutes for changes to propagate, then try again.

---

### Issue: Port number is different (e.g., 5001 instead of 5000)

**Solution**: When you run `flutter run -d chrome`, check the terminal output for the actual port:

```
Launching lib\main.dart on Chrome in debug mode...
Building for web...
Compiling dart to JavaScript...

To open DevTools, press 'd' or visit http://localhost:5001   <-- CHECK THIS PORT
```

Add this URL to your Google Cloud Console redirect URIs:

```
http://localhost:YOUR_PORT/
```

Then update login_page.dart:

```dart
redirectTo: 'http://localhost:YOUR_PORT/', // Use your actual port
```

---

### Issue: "Access blocked: This app's request is invalid"

**Solution**: This usually means:

1. ❌ Client ID/Secret are wrong → Re-copy them from Google Cloud Console
2. ❌ Redirect URI not added → Add it to Google Cloud Console
3. ❌ Google+ API not enabled → Enable it in Google Cloud Console

Double-check all three, wait 5-10 minutes, and try again.

---

### Issue: App redirects but doesn't show Dashboard

**Solution**:

1. Check browser console (F12) for errors
2. Check if Supabase can connect (check your Internet connection)
3. Try logging out and in again
4. Clear browser cache: `Ctrl+Shift+Delete`

---

## Summary Checklist

- [ ] Created Google Cloud Project
- [ ] Enabled Google+ API
- [ ] Created OAuth credentials (got Client ID & Secret)
- [ ] Added all redirect URIs in Google Cloud Console
- [ ] Added credentials to Supabase (enabled Google provider)
- [ ] Code is already updated ✅
- [ ] Ran `flutter run -d chrome`
- [ ] Tested Google login - Success! ✅

---

## Need Help?

If you're still stuck:

1. Open `http://localhost:YOUR_PORT/` in your browser
2. Press **F12** to open Developer Tools
3. Go to **Console** tab
4. Click "Sign in with Google"
5. Copy any error messages and check them against "Common Issues" above

---

## For Production Deployment

When deploying to production, add your production domain:

```
https://your-domain.com/
https://your-domain.com/callback
```

Make sure to update login_page.dart:

```dart
redirectTo: 'https://your-domain.com/',
```

---

**Once you complete these steps, your Google OAuth login will work!** 🎉
