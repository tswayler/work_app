import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CredentialStorage {
  final _storage = const FlutterSecureStorage();

  static const _keyEmail = 'user_email';
  static const _keyPassword = 'user_password';
  static const _keyIsLoggedIn = 'is_logged_in';

  Future<void> saveCredentials(String email, String password) async {
    await _storage.write(key: _keyEmail, value: email);
    await _storage.write(key: _keyPassword, value: password);
  }

  Future<Map<String, String>> getCredentials() async {
    final email = await _storage.read(key: _keyEmail) ?? '';
    final password = await _storage.read(key: _keyPassword) ?? '';
    return {'email': email, 'password': password};
  }

  Future<void> clearCredentials() async {
    await _storage.deleteAll();
  }

  Future<void> setLoggedIn(bool value) async {
    await _storage.write(key: _keyIsLoggedIn, value: value.toString());
  }

  Future<bool> getLoggedIn() async {
    final value = await _storage.read(key: _keyIsLoggedIn);
    return value == 'true';
  }
}
