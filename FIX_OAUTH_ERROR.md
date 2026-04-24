# Exact Steps to Fix the Google OAuth Error

## Error You're Seeing:

```
Error 400: redirect_uri_mismatch
The redirect_uri parameter does not match the registered redirect URIs.
```

---

## What This Means

Your app is trying to redirect to Google with a URL that **doesn't exist in Google Cloud Console**.

```
Your App → Tries to use: http://localhost:5000/
              ↓
Google Cloud Console → Has registered: [nothing / different URL]
              ↓
Google rejects it → Error 400 ❌
```

---

## The Fix: 4 Simple Actions

### ACTION 1: Identify Your App's URL ✍️

Run your app:

```bash
flutter run -d chrome
```

**Look for** the localhost URL in your browser or terminal:

- Usually: `http://localhost:5000:...`
- Or: `http://localhost:3000`
- Or: Check the Chrome address bar

**Copy this URL** (we'll use it next)

---

### ACTION 2: Add It to Google Cloud Console 📝

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Click **APIs & Services** (left sidebar)
3. Click **Credentials**
4. Find and click your **OAuth 2.0 Client ID** (under "Application name")
5. Click **Edit** (pencil icon)
6. Scroll down to **Authorized redirect URIs**
7. Click **+ ADD URI** and paste:

   ```
   http://localhost:5000/
   ```

   (Replace 5000 with your actual port if different)

8. Click **Save** at the bottom
9. **⏱️ WAIT 5-10 MINUTES** ← This is important!

✅ Done with Google Cloud

---

### ACTION 3: Verify Supabase ✅

1. Go to [Supabase Dashboard](https://app.supabase.co/)
2. Select your project: **Samal Island Ferry System**
3. Click **Authentication** (left sidebar)
4. Click **Providers**
5. Find **Google** and click it
6. Make sure **Enable Sign-in with Google** is toggled **ON** ✅
7. Copy from Google Cloud Console:
   - **Client ID** (paste here)
   - **Client Secret** (paste here)
8. Click **Save**

✅ Done with Supabase

---

### ACTION 4: Test Your App 🧪

1. Go back to your terminal where you ran `flutter run`
2. Press **R** to hot-reload the app
3. Or close and re-run: `flutter run -d chrome`
4. Click the **"Sign in with Google"** button
5. You should see Google login screen
6. Sign in with your Google account
7. You should see the **Dashboard** ✅

---

## If It Still Doesn't Work

### Checklist:

- ✅ You added redirect URI to Google Cloud Console?
- ✅ You waited 5-10 minutes?
- ✅ You saved Supabase settings?
- ✅ Your Client ID & Secret in Supabase match Google Cloud?
- ✅ Google+ API is enabled in Google Cloud?

### Try This:

1. Clear browser cache: `Ctrl+Shift+Delete`
2. Close the app: `Ctrl+C` in terminal
3. Wait 2 minutes
4. Run again: `flutter run -d chrome`

---

## All Redirect URLs (Use All for Maximum Compatibility)

Add **all of these** to Google Cloud Console → Authorized redirect URIs:

```
http://localhost:5000/
http://localhost:3000/
https://bwdhxydqqzlvnmyjsklj.supabase.co/auth/v1/callback
```

This way it works no matter which port or environment you use.

---

## Screenshots/Visual Guide

### Where to Add Redirect URI in Google Cloud:

```
Google Cloud Console
  ↓
APIs & Services
  ↓
Credentials
  ↓
Click your OAuth Client ID
  ↓
Edit
  ↓
Authorized redirect URIs section
  ↓
+ ADD URI
  ↓
Paste: http://localhost:5000/
  ↓
Save
```

### Where to Enable Google in Supabase:

```
Supabase Dashboard
  ↓
Authentication
  ↓
Providers
  ↓
Google
  ↓
Toggle "Enable Sign-in with Google" → ON
  ↓
Paste Client ID & Secret
  ↓
Save
```

---

## Summary

| Step | Action                             | Status         |
| ---- | ---------------------------------- | -------------- |
| 1    | Note your app's localhost URL      | ✏️ Do this     |
| 2    | Add URL to Google Cloud Console    | 📝 Do this     |
| 3    | Wait 5-10 minutes                  | ⏱️ Don't skip! |
| 4    | Verify Supabase has Google enabled | ✅ Check this  |
| 5    | Test your app                      | 🧪 Do this     |

---

## Code Already Updated ✅

The app code has been updated:

```dart
// login_page.dart
redirectTo: 'http://localhost:5000/', // ← Already set
```

No code changes needed!

---

## Success! 🎉

Once you complete these steps, you'll see:

1. Click "Sign in with Google"
2. Google login screen appears
3. Sign in
4. Redirected to Dashboard
5. App works! ✅

---

**If you're new to OAuth:**

- Think of it like showing your passport at an airport
- Google needs to know WHERE you're coming from
- So you tell Google: "My app runs at `http://localhost:5000/`"
- When login is done, Google sends you back to that address
- If the address doesn't match, Google says "I don't know you" → Error 400

---

**Need more help?** See `GOOGLE_OAUTH_SETUP.md` for detailed setup
