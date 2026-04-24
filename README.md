# SeaQueue - Queue Management Admin Panel

A Flutter Web application admin panel for managing queue operations, resources, schedules, and queue status using Supabase.

## Project Overview

This admin panel allows administrators to:

- **Authenticate** via Google Sign-In
- **View Dashboard** with real-time queue status
- **Manage Barges** (CRUD operations)
- **Manage Schedules** (CRUD operations)
- **Update Queue Status** with real-time tracking

## Features

### 1. Authentication

- Google OAuth integration with Supabase Auth
- Automatic redirection after login to Dashboard
- Logout functionality

### 2. Dashboard

- Display latest queue status
- Show waiting vehicles and passengers
- Display weather conditions
- Calculate estimated wait time: `(waiting_vehicles / 10) * 5`

### 3. Barge Management

- View all barges in a data table
- Add new barges with vehicle/passenger capacity
- Edit barge details
- Delete barges
- Set barge status (active, inactive, maintenance)

### 4. Schedule Management

- Create ferry schedules
- Assign schedules to barges
- Set departure times and days
- Choose ports (Sasa/Samal)
- Edit and delete schedules

### 5. Queue Update Panel

- Submit queue status updates
- Select port (Sasa/Samal)
- Input waiting vehicles and passengers
- Set weather condition
- View recent queue updates (last 10)
- Auto-refresh dashboard after submission

## Project Structure

```
lib/
├── main.dart                    # App entry point & initialization
├── supabase_service.dart        # Supabase configuration & client
├── pages/
│   ├── login_page.dart          # Google OAuth login
│   ├── dashboard_page.dart      # Main admin dashboard with sidebar
│   ├── barge_page.dart          # Barge CRUD management
│   ├── schedule_page.dart       # Schedule CRUD management
│   └── queue_page.dart          # Queue status updates & history
├── models/
│   ├── barge.dart               # Barge model with JSON serialization
│   ├── schedule.dart            # Schedule model with JSON serialization
│   └── queue_status.dart        # QueueStatus model with calculations
└── widgets/                     # Reusable widgets (for future use)
```

## Setup Instructions

### Prerequisites

- Flutter SDK >= 3.0.0
- Dart SDK compatible with Flutter
- Supabase account with configured project

### Installation Steps

1. **Clone/Open the Project**

   ```bash
   cd seaqueue_admin
   ```

2. **Install Dependencies**

   ```bash
   flutter pub get
   ```

3. **Configure Firebase/Google OAuth** (On Supabase Dashboard)
   - Go to your Supabase Project Settings
   - Enable Google OAuth provider
   - Add your Google OAuth 2.0 credentials from Google Cloud Console
   - Configure redirect URIs for web

4. **Run the App**
   ```bash
   flutter run -d chrome
   ```

## Supabase Configuration

### Database Credentials (Already configured in `supabase_service.dart`)

- **Project URL**: `https://bwdhxydqqzlvnmyjsklj.supabase.co`
- **Publishable Key**: `sb_publishable_707tcwCL5NuH_jTDqLihYw_cHfr9eor`

### Database Tables Required

#### 1. `barge` Table

```sql
CREATE TABLE barge (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  vehicle_capacity INTEGER NOT NULL,
  passenger_capacity INTEGER NOT NULL,
  status TEXT DEFAULT 'active',
  image_url TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);
```

#### 2. `schedules` Table

```sql
CREATE TABLE schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  barge_id UUID REFERENCES barge(id) ON DELETE CASCADE,
  origin_port TEXT NOT NULL CHECK (origin_port IN ('Sasa', 'Samal')),
  departure_time TIME NOT NULL,
  day_of_week TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);
```

#### 3. `queue_status` Table (INSERT ONLY)

```sql
CREATE TABLE queue_status (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at TIMESTAMPTZ DEFAULT now(),
  port TEXT NOT NULL CHECK (port IN ('Sasa', 'Samal')),
  waiting_vehicles INTEGER NOT NULL DEFAULT 0,
  waiting_passengers INTEGER NOT NULL DEFAULT 0,
  weather_condition TEXT DEFAULT 'Clear'
);
```

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  supabase_flutter: ^2.8.0
  google_sign_in: ^6.2.1
```

## Key Features Explained

### Simple Architecture

- Uses `setState` for state management (beginner-friendly)
- No BLoC or Riverpod complexity
- Direct Supabase integration
- Clean file organization

### Responsive Web UI

- Sidebar navigation layout
- Responsive grid layouts
- Mobile-friendly cards and tables
- Clean Material Design 3 theme

### Real-time Updates

- Stream builders for auth state
- Auto-refresh after data changes
- Recent updates sidebar in Queue page

## Usage Guide

### Adding a Barge

1. Navigate to "Barge" page via sidebar
2. Click "Add Barge" button
3. Fill in details (name, capacity)
4. Select status
5. Click "Save"

### Creating a Schedule

1. Go to "Schedule" page
2. Click "Add Schedule"
3. Select a barge from dropdown
4. Choose day and port
5. Enter departure time (HH:mm format)
6. Click "Save"

### Updating Queue Status

1. Navigate to "Queue" page
2. Select port (Sasa or Samal)
3. Enter number of waiting vehicles
4. Enter number of waiting passengers
5. Select weather condition
6. Click "Submit Queue Update"
7. Dashboard will auto-refresh with new data

## Important Notes

1. **Queue Status is INSERT ONLY** - Every submission creates a new record, doesn't update existing ones
2. **Estimated Wait Time** is calculated automatically: `(vehicles / 10) * 5`
3. **Google OAuth** must be configured in Supabase before login works
4. **Web Platform** - This app is configured for Flutter Web (Chrome)

## Customization

### Changing Colors

Edit the theme in `main.dart`:

```dart
theme: ThemeData(
  primarySwatch: Colors.blue,
  useMaterial3: true,
),
```

### Adding New Fields

1. Add field to database table
2. Update model (in `models/`)
3. Update forms in pages
4. Add display in relevant pages

### Modifying Estimated Wait Time Formula

Edit in `lib/models/queue_status.dart`:

```dart
int getEstimatedWaitTime() {
  return ((waitingVehicles / 10) * 5).toInt(); // Change formula here
}
```

## Troubleshooting

### "Unsupported operation: \_library" Error

- Make sure you're running on Flutter Web: `flutter run -d chrome`
- Check that Flutter SDK is properly installed

### Google OAuth Not Working

- Ensure OAuth credentials are configured in Supabase
- Check redirect URIs are correct
- Verify Google Cloud project has Google+ API enabled

### Database Connection Issues

- Verify Supabase URL and key are correct
- Check database tables exist
- Ensure Row Level Security (RLS) policies allow authenticated users

## Future Enhancements

Suggested features to add:

- Real-time notifications for queue updates
- Export queue data to CSV
- Chart visualization of queue trends
- Multiple user roles (Admin, Operator)
- Email alerts for queue thresholds
- Mobile app version

## Support

For issues or questions:

1. Check Supabase dashboard for database status
2. Review Flutter console for error messages
3. Verify all dependencies are installed: `flutter pub get`
4. Clear cache: `flutter clean && flutter pub get`

---

Built with ❤️ using Flutter and Supabase
