import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase service for managing database operations and real-time subscriptions
class SupabaseService {
  static const String supabaseUrl = 'your_supabase_url';
  static const String supabaseAnonKey = 'your_supabase_anon_key';

  static SupabaseClient? _client;

  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }
    return _client!;
  }

  /// Initialize Supabase client
  static Future<void> initialize() async {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      _client = Supabase.instance.client;
    } catch (e) {
      print('Error initializing Supabase: $e');
      rethrow;
    }
  }

  /// Get current user
  static User? get currentUser => _client?.auth.currentUser;

  /// Check if user is authenticated
  static bool get isAuthenticated => currentUser != null;

  /// Sign in with email and password
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      print('Error signing in: $e');
      rethrow;
    }
  }

  /// Sign up with email and password
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    try {
      return await client.auth.signUp(
        email: email,
        password: password,
        data: data,
      );
    } catch (e) {
      print('Error signing up: $e');
      rethrow;
    }
  }

  /// Sign out
  static Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }

  /// Reset password for email
  static Future<void> resetPasswordForEmail(String email) async {
    try {
      await client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'com.roktalap.app://reset-password',
      );
    } catch (e) {
      print('Error sending password reset email: $e');
      rethrow;
    }
  }

  /// Update user password
  static Future<UserResponse> updatePassword(String newPassword) async {
    try {
      return await client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      print('Error updating password: $e');
      rethrow;
    }
  }

  /// Update user profile data
  static Future<UserResponse> updateUserProfile(
      Map<String, dynamic> data) async {
    try {
      return await client.auth.updateUser(
        UserAttributes(data: data),
      );
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  /// Get user profile from database
  static Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response =
          await client.from('profiles').select().eq('id', userId).maybeSingle();
      return response;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  /// Create or update user profile in database
  static Future<void> upsertUserProfile(Map<String, dynamic> profile) async {
    try {
      await client.from('profiles').upsert(profile);
    } catch (e) {
      print('Error upserting user profile: $e');
      rethrow;
    }
  }
}
