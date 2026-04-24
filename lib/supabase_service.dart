// Supabase Service - Centralized Supabase initialization
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:html' as html;

class SupabaseService {
  // Supabase configuration
  static const String supabaseUrl = 'https://bwdhxydqqzlvnmyjsklj.supabase.co';
  static const String supabaseKey =
      'sb_publishable_707tcwCL5NuH_jTDqLihYw_cHfr9eor';

  // Initialize Supabase
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseKey,
    );
  }

  // Get Supabase client instance
  static SupabaseClient get client => Supabase.instance.client;

  // Get current user
  static User? get currentUser => client.auth.currentUser;

  // Check if user is authenticated
  static bool get isAuthenticated => currentUser != null;

  // Sign up with email and password (no email verification required)
  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
    );

    // Send welcome email after signup (uses SendGrid)
    if (response.user != null) {
      await sendWelcomeEmail(email);
    }

    return response;
  }

  // Send welcome email via SendGrid
  static Future<void> sendWelcomeEmail(String email) async {
    try {
      print('Sending welcome email to: $email');

      // Call the Supabase Edge Function
      final response = await client.functions.invoke(
        'send-login-email',
        body: {
          'email': email,
          'type': 'welcome',
        },
      );

      print('✅ Welcome email sent successfully to $email');
    } catch (e) {
      print('⚠️ Error sending welcome email: $e');
      // Continue even if email sending fails - don't block signup
    }
  }

  // Sign in with email and password
  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    return response;
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      // Sign out from Supabase
      await client.auth.signOut();

      // Clear all browser storage to prevent automatic re-login
      // This clears localStorage which Supabase uses for session persistence
      html.window.localStorage.clear();

      // Also clear sessionStorage
      html.window.sessionStorage.clear();

      // Clear all cookies to ensure Google OAuth session is cleared
      final cookies = html.document.cookie;
      if (cookies != null && cookies.isNotEmpty) {
        final cookieList = cookies.split(';');
        for (var cookie in cookieList) {
          final cookieKey = cookie.split('=')[0].trim();
          html.document.cookie =
              '$cookieKey=; expires=Thu, 01 Jan 1970 00:00:00 UTC; path=/;';
        }
      }

      print('✅ Signed out successfully and cleared all sessions');
    } catch (e) {
      print('⚠️ Error during sign out: $e');
      rethrow;
    }
  }
}
