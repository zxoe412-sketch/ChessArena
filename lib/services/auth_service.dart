import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _client = Supabase.instance.client;
  Future<void> googleLogin() => _client.auth.signInWithOAuth(
    OAuthProvider.google,
    redirectTo: 'io.supabase.chessarena://login-callback/',
  );
  Future<void> signOut() => _client.auth.signOut();
}
