import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _client = Supabase.instance.client;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
  User? get currentUser => _client.auth.currentUser;

  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signUp(
    String email,
    String password, {
    Map<String, dynamic>? metadata,
  }) async {
    await _client.auth.signUp(email: email, password: password, data: metadata);
  }

  Future<void> signOut() => _client.auth.signOut();
}
