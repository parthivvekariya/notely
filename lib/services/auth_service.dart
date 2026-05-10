import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Currently authenticated user, null if not logged in.
  User? get currentUser => _client.auth.currentUser;

  /// Stream that emits on every auth state change (login, logout, token refresh).
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Signs up a new user with [email] and [password].
  /// Throws [AuthException] on failure.
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
    );
    // If email confirmation is disabled in Supabase dashboard,
    // the user session is available immediately.
    if (response.user == null) {
      throw const AuthException(
        'Sign up failed. Please try again.',
      );
    }
  }

  /// Signs in an existing user with [email] and [password].
  /// Throws [AuthException] on failure.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Signs out the current user and clears the local session.
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
