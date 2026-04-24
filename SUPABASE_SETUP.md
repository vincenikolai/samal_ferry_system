# Supabase Setup Checklist

Complete this checklist to ensure Supabase is properly configured for the admin panel.

## Database Setup ✅

### Tables

- [ ] `barge` table created with columns: id, name, vehicle_capacity, passenger_capacity, status, image_url
- [ ] `schedules` table created with columns: id, barge_id, origin_port, departure_time, day_of_week
- [ ] `queue_status` table created with columns: id, created_at, port, waiting_vehicles, waiting_passengers, weather_condition

### Row Level Security (RLS)

- [ ] RLS enabled on `barge` table
- [ ] RLS enabled on `schedules` table
- [ ] RLS enabled on `queue_status` table
- [ ] Policies created to allow authenticated users to:
  - [ ] SELECT from all tables
  - [ ] INSERT into all tables
  - [ ] UPDATE barge and schedules
  - [ ] DELETE from barge and schedules

### Sample Data (Optional)

- [ ] Add 2-3 sample barges for testing
- [ ] Create 2-3 sample schedules
- [ ] Add initial queue_status record

## Authentication Setup ✅

### Google OAuth

- [ ] Created Google Cloud Project
- [ ] Generated OAuth 2.0 credentials (Client ID & Secret)
- [ ] Enabled Google+ API
- [ ] Configured authorized redirect URIs:
  - `http://localhost:5000/callback` (local testing)
  - `http://localhost:5000` (local testing)
  - Your production domain/callback URLs
- [ ] Added credentials to Supabase > Authentication > Google provider

### Supabase Auth Settings

- [ ] Email/Password disabled (if Google-only login)
- [ ] Auto-confirm email disabled (Google handles this)
- [ ] Email templates customized (optional)

## API Configuration ✅

### Supabase Keys

- [ ] Project URL verified: `https://bwdhxydqqzlvnmyjsklj.supabase.co`
- [ ] Publishable key verified: `sb_publishable_707tcwCL5NuH_jTDqLihYw_cHfr9eor`
- [ ] Keys correctly placed in `lib/supabase_service.dart`

### CORS Settings

- [ ] CORS enabled for web domain
- [ ] Localhost allowed: `http://localhost:5000`

## Flutter Project Setup ✅

### Dependencies

- [ ] `pubspec.yaml` has all required packages:
  - [ ] `supabase_flutter: ^2.8.0`
  - [ ] `google_sign_in: ^6.2.1`
- [ ] `flutter pub get` executed successfully
- [ ] No dependency conflicts

### Project Structure

- [ ] All files in `lib/` directory:
  - [ ] `main.dart`
  - [ ] `supabase_service.dart`
  - [ ] `pages/` folder with all page files
  - [ ] `models/` folder with all model files
- [ ] No errors in Flutter analysis: `flutter analyze`

## Testing Checklist ✅

### Authentication Flow

- [ ] App launches without errors
- [ ] Login page displays Google Sign-In button
- [ ] Google Sign-In redirects to auth
- [ ] After login, redirected to Dashboard
- [ ] User info displayed (if implemented)
- [ ] Logout button works

### Dashboard Functionality

- [ ] Dashboard displays latest queue status
- [ ] Queue stats display correctly
- [ ] Estimated wait time calculates correctly
- [ ] Real-time updates work (if implemented)

### Barge Management

- [ ] Can view list of barges
- [ ] Can create new barge
- [ ] Can edit existing barge
- [ ] Can delete barge
- [ ] Validations work (required fields)
- [ ] Success messages display

### Schedule Management

- [ ] Can view list of schedules
- [ ] Can create new schedule
- [ ] Barge dropdown populates correctly
- [ ] Can edit existing schedule
- [ ] Can delete schedule
- [ ] Day and port dropdowns work

### Queue Management

- [ ] Can fill out queue form
- [ ] Can submit queue update
- [ ] Queue status inserted to database (not updated)
- [ ] Form clears after submission
- [ ] Dashboard updates with new data
- [ ] Recent queue history displays
- [ ] Estimated wait time shows in history

## Browser Testing ✅

Test in multiple browsers:

- [ ] Chrome (recommended)
- [ ] Firefox
- [ ] Safari
- [ ] Edge

Check:

- [ ] Layout is responsive
- [ ] All buttons are clickable
- [ ] Forms are usable
- [ ] No console errors (F12)
- [ ] Network requests succeed (Supabase calls)

## Performance Checks ✅

- [ ] App loads in < 3 seconds
- [ ] Dashboard loads data quickly
- [ ] Table scrolling is smooth
- [ ] Forms are responsive
- [ ] No memory leaks (check browser memory usage)

## Security Checklist ✅

- [ ] Only authenticated users can access (Google login required)
- [ ] Logout properly clears auth
- [ ] RLS policies prevent unauthorized access
- [ ] No sensitive data in logs
- [ ] Supabase keys are valid
- [ ] HTTPS used in production

## Deployment Readiness ✅

When ready to deploy:

- [ ] All features tested on local machine
- [ ] No debug prints in production code
- [ ] Error handling implemented
- [ ] Loading states show for all operations
- [ ] Redirect URIs updated for production domain
- [ ] Environment configuration handled (if needed)

---

## Quick SQL Setup Copy-Paste

If you need to quickly set up the database, copy this into Supabase SQL Editor:

```sql
-- Create Tables
CREATE TABLE barge (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  vehicle_capacity integer not null,
  passenger_capacity integer not null,
  status text default 'active',
  image_url text,
  created_at timestamp default now()
);

CREATE TABLE schedules (
  id uuid primary key default gen_random_uuid(),
  barge_id uuid not null references barge(id) on delete cascade,
  origin_port text not null check (origin_port in ('Sasa', 'Samal')),
  departure_time time not null,
  day_of_week text not null,
  created_at timestamp default now()
);

CREATE TABLE queue_status (
  id uuid primary key default gen_random_uuid(),
  created_at timestamp default now(),
  port text not null check (port in ('Sasa', 'Samal')),
  waiting_vehicles integer default 0,
  waiting_passengers integer default 0,
  weather_condition text default 'Clear'
);

-- Enable RLS
ALTER TABLE barge ENABLE ROW LEVEL SECURITY;
ALTER TABLE schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE queue_status ENABLE ROW LEVEL SECURITY;

-- Create Policies (simplified - allows authenticated users)
CREATE POLICY "Barge Select" ON barge FOR SELECT USING (auth.role() = 'authenticated_user');
CREATE POLICY "Barge Insert" ON barge FOR INSERT WITH CHECK (auth.role() = 'authenticated_user');
CREATE POLICY "Barge Update" ON barge FOR UPDATE USING (auth.role() = 'authenticated_user');
CREATE POLICY "Barge Delete" ON barge FOR DELETE USING (auth.role() = 'authenticated_user');

CREATE POLICY "Schedule Select" ON schedules FOR SELECT USING (auth.role() = 'authenticated_user');
CREATE POLICY "Schedule Insert" ON schedules FOR INSERT WITH CHECK (auth.role() = 'authenticated_user');
CREATE POLICY "Schedule Update" ON schedules FOR UPDATE USING (auth.role() = 'authenticated_user');
CREATE POLICY "Schedule Delete" ON schedules FOR DELETE USING (auth.role() = 'authenticated_user');

CREATE POLICY "Queue Select" ON queue_status FOR SELECT USING (auth.role() = 'authenticated_user');
CREATE POLICY "Queue Insert" ON queue_status FOR INSERT WITH CHECK (auth.role() = 'authenticated_user');
```

---

**Once all checked, you're ready to run the app!** 🚀

```bash
flutter run -d chrome
```
