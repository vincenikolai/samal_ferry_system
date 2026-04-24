// Vince Nikolai B. Ledesma

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase before running the app
  await SupabaseService.initialize();

  // Add error handler for the entire app
  FlutterError.onError = (errorDetails) {
    debugPrint('Flutter Error: ${errorDetails.exception}');
    debugPrintStack(stackTrace: errorDetails.stack);
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SeaQueue Admin Panel',
      theme: ThemeData(
        primaryColor: const Color(0xFF00294D),
        primarySwatch: Colors.blue,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F9FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF00294D),
          elevation: 0,
          centerTitle: false,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0066CC),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late Future<void> _authInitFuture;

  @override
  void initState() {
    super.initState();
    _authInitFuture = _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    await Future.delayed(const Duration(seconds: 2));
    final currentUser = SupabaseService.client.auth.currentUser;
    debugPrint('Initial Auth Check - Current User: ${currentUser?.id}');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _authInitFuture,
      builder: (context, futureSnapshot) {
        if (futureSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return StreamBuilder<AuthState>(
          stream: SupabaseService.client.auth.onAuthStateChange,
          builder: (context, snapshot) {
            debugPrint(
                'StreamBuilder - Connection: ${snapshot.connectionState}');
            debugPrint('StreamBuilder - HasData: ${snapshot.hasData}');
            debugPrint('StreamBuilder - HasError: ${snapshot.hasError}');

            // Error handling
            if (snapshot.hasError) {
              debugPrint('Auth Error: ${snapshot.error}');
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'Error: ${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _authInitFuture = _initializeAuth();
                          });
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            try {
              // Get the auth event and session
              final authEvent = snapshot.data;
              final session = authEvent?.session;
              final user = session?.user;

              debugPrint('Auth Event Type: ${authEvent?.event}');
              debugPrint('User ID: ${user?.id}');
              debugPrint('User Email: ${user?.email}');

              // User is authenticated
              if (user != null && user.id.isNotEmpty) {
                debugPrint('✅ AUTH SUCCESS - Navigating to Dashboard');
                return const DashboardPage();
              }

              // No user - show login
              debugPrint('❌ NO AUTH - Showing Login Page');
              return const LoginPage();
            } catch (e) {
              debugPrint('Exception in auth check: $e');
              return const LoginPage();
            }
          },
        );
      },
    );
  }
}
