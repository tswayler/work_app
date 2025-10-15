// lib/core/auth/token_store.dart
import 'package:shared_preferences/shared_preferences.dart';

abstract class TokenStore {
  Future<void> save(String token);
  Future<String?> read();
  Future<void> clear();
}

class PrefsTokenStore implements TokenStore {
  static const _k = 'auth_token';
  @override Future<void> save(String t) async => (await SharedPreferences.getInstance()).setString(_k, t);
  @override Future<String?> read() async => (await SharedPreferences.getInstance()).getString(_k);
  @override Future<void> clear() async => (await SharedPreferences.getInstance()).remove(_k);
}
