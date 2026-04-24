# Quick Fix: OAuth redirect_uri_mismatch Error

## The Problem

You're getting: **Error 400: redirect_uri_mismatch**

This means the redirect URL doesn't match between your app and Google Cloud Console.

---

## Quick Fix (3 Steps)

### 1️⃣ Find Your App's Redirect URL

When you run the app:

```bash
flutter run -d chrome
```

Look at the terminal/browser address bar. Note the URL (e.g., `http://localhost:5000/`)

### 2️⃣ Add to Google Cloud Console

Go to [Google Cloud Console](https://console.cloud.google.com/):

1. **APIs & Services** → **Credentials**
2. Find your OAuth Client ID
3. Click to edit
4. Under "**Authorized redirect URIs**", add:
   - `http://localhost:YOUR_PORT/` (replace YOUR_PORT)
   - Example: `http://localhost:5000/`
5. Click **Save**
6. **Wait 5-10 minutes** for changes to apply

### 3️⃣ Verify Supabase Configuration

Go to [Supabase Dashboard](https://app.supabase.com/):

1. **Authentication** → **Providers** → **Google**
2. Make sure it's **Enabled** (toggle on)
3. Paste your Google Cloud credentials:
   - **Client ID**
   - **Client Secret**
4. Click **Save**

---

## That's It!

Now try again:

```bash
flutter run -d chrome
```

Click "Sign in with Google" and it should work! ✅

---

## Still Not Working?

Check this checklist:

- [ ] You added the exact localhost URL to Google Cloud Console
- [ ] You waited 5-10 minutes after saving
- [ ] Google+ API is enabled in Google Cloud
- [ ] Client ID and Secret are correct in Supabase
- [ ] The app is running on `http://localhost:` (not HTTPS)

---

## Common Redirect URLs

Copy-paste the one matching your setup:

```
# Local development (most common)
http://localhost:5000/
http://localhost:3000/

# Supabase callback (also add this)
https://bwdhxydqqzlvnmyjsklj.supabase.co/auth/v1/callback

# Production (when you deploy)
https://your-domain.com/
```

**Add ALL of these** to Google Cloud Console for maximum compatibility.

---

## Visual Step-by-Step

### In Google Cloud Console:

1. Go to Credentials
2. Click your OAuth 2.0 Client ID
3. Scroll to "Authorized redirect URIs"
4. Add: `http://localhost:5000/`
5. Click Save
6. Wait 5-10 minutes

### In Supabase:

1. Go to Authentication → Providers
2. Enable Google
3. Paste Client ID & Secret from Google Cloud
4. Click Save

### In Your Terminal:

```bash
flutter run -d chrome
```

### In Your Browser:

Click "Sign in with Google"

### Result:

✅ Should redirect to Dashboard

---

Done! If you need more detailed help, see **GOOGLE_OAUTH_SETUP.md**
