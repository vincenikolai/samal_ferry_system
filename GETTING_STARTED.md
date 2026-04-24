# Getting Started - Quick Setup Guide

## 1. Install Flutter (if not already done)

```bash
# Check if Flutter is installed
flutter --version

# If not, install from: https://flutter.dev/docs/get-started/install
```

## 2. In Project Directory

```bash
# Get all dependencies
flutter pub get

# List available devices
flutter devices
```

## 3. Run the App

```bash
# Run on Chrome (Web)
flutter run -d chrome

# Or with hot reload
flutter run -d chrome --debug
```

## 4. First Time Setup on Supabase

### Create Database Tables

Go to Supabase Dashboard > SQL Editor and run:

```sql
-- Create barge table
CREATE TABLE barge (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  vehicle_capacity integer not null,
  passenger_capacity integer not null,
  status text default 'active',
  image_url text,
  created_at timestamp default now()
);

-- Create schedules table
CREATE TABLE schedules (
  id uuid primary key default gen_random_uuid(),
  barge_id uuid not null references barge(id) on delete cascade,
  origin_port text not null,
  departure_time time not null,
  day_of_week text not null,
  created_at timestamp default now()
);

-- Create queue_status table (INSERT ONLY - DO NOT UPDATE)
CREATE TABLE queue_status (
  id uuid primary key default gen_random_uuid(),
  created_at timestamp default now(),
  port text not null,
  waiting_vehicles integer default 0,
  waiting_passengers integer default 0,
  weather_condition text default 'Clear'
);
```

### Enable Row Level Security (RLS)

```sql
-- Enable RLS on all tables
ALTER TABLE barge ENABLE ROW LEVEL SECURITY;
ALTER TABLE schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE queue_status ENABLE ROW LEVEL SECURITY;

-- Create policies to allow authenticated users
CREATE POLICY "Authenticated users can select barge"
  ON barge FOR SELECT
  USING (auth.role() = 'authenticated_user');

CREATE POLICY "Authenticated users can insert barge"
  ON barge FOR INSERT
  WITH CHECK (auth.role() = 'authenticated_user');

CREATE POLICY "Authenticated users can update barge"
  ON barge FOR UPDATE
  USING (auth.role() = 'authenticated_user');

CREATE POLICY "Authenticated users can delete barge"
  ON barge FOR DELETE
  USING (auth.role() = 'authenticated_user');

-- Similar policies for schedules and queue_status...
CREATE POLICY "Authenticated users can select schedules"
  ON schedules FOR SELECT
  USING (auth.role() = 'authenticated_user');

CREATE POLICY "Authenticated users can insert schedules"
  ON schedules FOR INSERT
  WITH CHECK (auth.role() = 'authenticated_user');

CREATE POLICY "Authenticated users can update schedules"
  ON schedules FOR UPDATE
  USING (auth.role() = 'authenticated_user');

CREATE POLICY "Authenticated users can delete schedules"
  ON schedules FOR DELETE
  USING (auth.role() = 'authenticated_user');

CREATE POLICY "Authenticated users can select queue_status"
  ON queue_status FOR SELECT
  USING (auth.role() = 'authenticated_user');

CREATE POLICY "Authenticated users can insert queue_status"
  ON queue_status FOR INSERT
  WITH CHECK (auth.role() = 'authenticated_user');
```

## 5. Configure Google OAuth

1. Go to your Supabase Project > Authentication > Providers
2. Enable "Google" provider
3. Get credentials from: https://console.cloud.google.com/
4. Add these OAuth 2.0 credentials from Google Cloud Console
5. Set redirect URI to: `http://localhost:5000/callback` (for local testing)

## 6. Test the App

1. App opens on `http://localhost:5000`
2. Click "Sign in with Google"
3. You should be redirected to Dashboard
4. Try adding a barge through the "Barge" page
5. Create a schedule
6. Update queue status through the "Queue" page
7. Check Dashboard for updated queue status

## Common Issues & Solutions

### Issue: "flutter: No devices found"

**Solution**: Make sure to run `flutter run -d chrome`

### Issue: "Supabase connection error"

**Solution**:

- Check internet connection
- Verify Supabase URL and key in `supabase_service.dart`
- Check that database tables exist

### Issue: "Google Sign-In fails"

**Solution**:

- Ensure Google OAuth is enabled in Supabase
- Check that OAuth credentials are properly configured
- Verify redirect URI is correct

### Issue: "CORS error in browser"

**Solution**:

- Make sure Supabase project is public
- Check browser console (F12) for specific error
- Try clearing browser cache: Ctrl+Shift+Delete

## Code Locations to Edit

### Change Supabase Credentials

File: `lib/supabase_service.dart`

```dart
static const String supabaseUrl = 'YOUR_URL';
static const String supabaseKey = 'YOUR_KEY';
```

### Change App Colors

File: `lib/main.dart`

```dart
theme: ThemeData(
  primarySwatch: Colors.blue, // Change this color
  useMaterial3: true,
),
```

### Change Wait Time Formula

File: `lib/models/queue_status.dart`

```dart
int getEstimatedWaitTime() {
  // Change formula here
  return ((waitingVehicles / 10) * 5).toInt();
}
```

## Next Steps

1. ✅ Install dependencies: `flutter pub get`
2. ✅ Create database tables
3. ✅ Enable Google OAuth
4. ✅ Run: `flutter run -d chrome`
5. ✅ Test all features
6. ✅ Customize styling as needed

## File Editing Guide

All files are human-readable and easy to edit:

- **Models** (lib/models/): Define data structures
- **Pages** (lib/pages/): CRUD forms and displays
- **Services** (lib/supabase_service.dart): Database operations
- **Main** (lib/main.dart): App initialization and theme

Every file has comments explaining what each section does.

---

Need help? Check the detailed README.md file!
