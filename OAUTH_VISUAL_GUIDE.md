# OAuth Flow Diagram & Visual Guide

## What Happens When You Click "Sign in with Google"

```
┌─────────────────────────────────────────────────────────────────┐
│  YOUR FLUTTER APP (http://localhost:5000)                       │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │ User clicks "Sign in with Google"                           ││
│  └──────────────────────┬──────────────────────────────────────┘│
│                         │                                        │
│  Code says:                                                      │
│  redirectTo: 'http://localhost:5000/'                           │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
                          │
                          │ (1) Send to Google:
                          │     "I want to log in"
                          │     "My redirect URL is:
                          │      http://localhost:5000/"
                          │
                          ▼
┌─────────────────────────────────────────────────────────────────┐
│  GOOGLE CLOUD CONSOLE (Checks registered URLs)                  │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │ Is http://localhost:5000/ registered?                       ││
│  │                                                              ││
│  │ ✅ YES → Allow login                                        ││
│  │ ❌ NO  → Error 400: redirect_uri_mismatch                   ││
│  └──────────────────────┬──────────────────────────────────────┘│
│                         │                                        │
└─────────────────────────┼────────────────────────────────────────┘
                          │
                          │ (2) If registered ✅:
                          │     Show Google Login
                          │
                          ▼
┌─────────────────────────────────────────────────────────────────┐
│  GOOGLE LOGIN PAGE                                               │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │ Email: _______________________                              ││
│  │ Password: ___________________                               ││
│  │                                                              ││
│  │ [ Sign in ]                                                 ││
│  └──────────────────────┬──────────────────────────────────────┘│
│                         │                                        │
│  User signs in          │                                        │
│                         ▼                                        │
│  (3) Redirect back to your app                                  │
│      at: http://localhost:5000/                                 │
└─────────────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────────┐
│  YOUR FLUTTER APP (Redirected back)                             │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │ Supabase verifies login                                     ││
│  │ Sets user session                                           ││
│  │ Navigates to Dashboard                                      ││
│  │                                                              ││
│  │ ✅ SUCCESS!                                                 ││
│  └─────────────────────────────────────────────────────────────┘│
│                                                                  │
│  User is now logged in and sees:                                │
│  - Dashboard                                                     │
│  - Sidebar with navigation                                      │
│  - Queue status data                                            │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## Where The Error Happens

```
❌ ERROR CASE:

┌──────────────────┐
│ YOUR APP sends   │
│ redirect_uri:    │
│ http://          │
│ localhost:5000/  │
└────────┬─────────┘
         │
         ▼
┌──────────────────────────────┐
│ GOOGLE CHECK:                │
│ Is this registered?          │
│                              │
│ [Checks list...]             │
│ [Not found]                  │
│                              │
│ ❌ REJECT → Error 400        │
└──────────────────────────────┘
```

---

## How To Fix It

```
✅ FIX:
Add redirect_uri to Google Cloud Console

┌────────────────────────────────────┐
│ GOOGLE CLOUD CONSOLE              │
│                                    │
│ Authorized redirect URIs:          │
│ ─────────────────────────────      │
│ ✓ http://localhost:5000/           │
│ ✓ http://localhost:3000/           │
│ ✓ https://...supabase.co/...       │
│                                    │
│ [ Save ]                           │
└────────────────────────────────────┘
         │
         ▼ (Wait 5-10 min)

Next time:
         │
         ▼
┌──────────────────────────────┐
│ GOOGLE CHECK:                │
│ Is this registered?          │
│                              │
│ [Checks list...]             │
│ [FOUND!]                     │
│                              │
│ ✅ ALLOW → Show login        │
└──────────────────────────────┘
```

---

## Setup Checklist (Visual)

```
STEP 1: Google Cloud Console
──────────────────────────────
☐ Go to Google Cloud Console
☐ Create project (or use existing)
☐ Enable Google+ API
☐ Create OAuth credentials
☐ Copy Client ID & Client Secret
☐ Add these redirect URIs:
   □ http://localhost:5000/
   □ http://localhost:3000/
   □ https://bwdhxydqqzlvnmyjsklj.supabase.co/auth/v1/callback
☐ Click Save
☐ Wait 5-10 minutes ⏰


STEP 2: Supabase Dashboard
──────────────────────────
☐ Go to Supabase
☐ Select your project
☐ Go to: Authentication → Providers
☐ Find Google
☐ Toggle: Enable Sign-in with Google
☐ Paste Client ID from Google Cloud
☐ Paste Client Secret from Google Cloud
☐ Click Save


STEP 3: Your Flutter App
────────────────────────
☐ Already fixed! ✅
☐ Code uses:
   redirectTo: 'http://localhost:5000/'


STEP 4: Test
────────────
☐ Run: flutter run -d chrome
☐ Click "Sign in with Google"
☐ See Google login screen
☐ Sign in
☐ See Dashboard ✅
```

---

## File Locations In Google Cloud Console

```
console.cloud.google.com

├─ APIs & Services
│  ├─ Library
│  │  └─ [Search for "Google+ API"]
│  │     └─ Enable ✅
│  │
│  └─ Credentials
│     └─ OAuth 2.0 Client IDs
│        └─ [Your app]
│           ├─ Authorized JavaScript Origins
│           │  └─ http://localhost:5000
│           │
│           └─ Authorized redirect URIs
│              ├─ http://localhost:5000/ ← Add this
│              ├─ http://localhost:3000/
│              └─ https://...supabase.co/auth/v1/callback
```

---

## File Locations In Supabase

```
app.supabase.co

Projects
└─ Samal Island Ferry System
   └─ Settings
      └─ Authentication
         └─ Providers
            └─ Google
               ├─ Enable toggle → ON ✅
               ├─ Client ID: [paste from Google]
               ├─ Client Secret: [paste from Google]
               └─ Save ✅
```

---

## What Each Credential Is

```
From Google Cloud Console:
┌─────────────────────────────────────────┐
│ CLIENT ID                               │
│ ┌─────────────────────────────────────┐ │
│ │ xxxxxxxxxxxxx.apps.googleusercontent.│ │
│ │ com                                   │ │
│ └─────────────────────────────────────┘ │
│ (Long string ending in .apps...)        │
│                                         │
│ CLIENT SECRET                           │
│ ┌─────────────────────────────────────┐ │
│ │ GOCS...xxx                           │ │
│ │ (Secret code, keep private!)         │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘

Paste BOTH in Supabase
```

---

## Timeline

```
Monday 9:00 AM
┌─────────────────────┐
│ Start setup         │
│ 5 minutes to do     │
└──────────┬──────────┘
           │
      WAIT │ 5-10 minutes
           │
Monday 9:10 AM
┌─────────────────────┐
│ Try logging in      │
│ Should work now! ✅  │
└─────────────────────┘
```

**Key lesson**: Google takes 5-10 minutes to apply URL changes

---

## Debugging Flow

```
Try to login
     │
     ▼
Got error?
     │
     ├─ Error 400: redirect_uri_mismatch
     │  └─ Check if URL is in Google Cloud Console ✓
     │     └─ Did you add it?
     │     └─ Did you wait 5-10 min?
     │
     ├─ Access blocked: invalid request
     │  └─ Check Client ID & Secret in Supabase ✓
     │     └─ Are they copied correctly?
     │     └─ Is Google enabled in Supabase?
     │
     └─ Some other error
        └─ Check browser console (F12)
        └─ Try clearing cache: Ctrl+Shift+Delete
        └─ Restart app: flutter run -d chrome
```

---

You've got this! 🚀 Follow the checklist above and you'll have OAuth working!
