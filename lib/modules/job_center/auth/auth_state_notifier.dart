import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:work_app/modules/job_center/data/job_center_mock_users.dart';
import 'package:work_app/modules/job_center/models/user_model.dart';
import '../data/local_storage.dart';   // <-- your existing local storage helpers


enum AuthStatus { guest, authenticated }

class AuthStateNotifier extends StateNotifier<AuthStatus> {
  AuthStateNotifier() : super(AuthStatus.guest);

  Future<void> loadAuthState() async {
    final isAuthenticated = await LocalStorage.getAuthState();
    state = isAuthenticated ? AuthStatus.authenticated : AuthStatus.guest;
  }

  /// Demo login: match by EMAIL (case-insensitive) against mockUsers.
  /// Returns true on success; logs every step for debugging.
  Future<bool> login(String identifier, String password) async {
    debugPrint('[Auth] login(identifier="$identifier", pwLen=${password.length})');

    // normalize identifier: remove all whitespace and lowercase
    final emailNorm = identifier.replaceAll(RegExp(r'\s+'), '').toLowerCase();
    debugPrint('[Auth] normalized identifier="$emailNorm"');

    // Show the available mock emails for debugging
    debugPrint('[Auth] mockUsers emails: ${mockUsers.map((u) => u.email).toList()}');

    User? found;
    for (final u in mockUsers) {
      final uEmail = (u.email.trim().toLowerCase());
      if (uEmail == emailNorm) {
        found = u;
        break;
      }
    }

    if (found == null) {
      debugPrint('[Auth] No user matched that email.');
      return false;
    }

    debugPrint('[Auth] Found user id=${found.id}, email=${found.email}');
    debugPrint('[Auth] Comparing password -> entered:"$password" vs stored:"${found.password}"');

    if (password != found.password) {
      debugPrint('[Auth] Password mismatch.');
      return false;
    }

    try {
      await LocalStorage.saveUserJson(found.toJsonString());
      await LocalStorage.saveAuthState(true);
      state = AuthStatus.authenticated;
      debugPrint('[Auth] Authenticated. User persisted to LocalStorage.');
      return true;
    } catch (e, st) {
      debugPrint('[Auth] Exception persisting user: $e\n$st');
      return false;
    }
  }

  Future<void> logOut() async {
    debugPrint('[Auth] logOut()');
    try {
      await LocalStorage.clearToken();
      await LocalStorage.clearUserData();
      await LocalStorage.saveAuthState(false);
    } catch (e, st) {
      debugPrint('[Auth] logout cleanup error: $e\n$st');
    } finally {
      state = AuthStatus.guest;
      debugPrint('[Auth] state -> guest');
    }
  }

  /// Demo stub: pick first mock user and sign in.
  Future<void> signInWithGoogle() async {
    debugPrint('[Auth] signInWithGoogle() demo stub');
    final user = mockUsers.first;
    await LocalStorage.saveUserJson(user.toJsonString());
    await LocalStorage.saveAuthState(true);
    state = AuthStatus.authenticated;
    debugPrint('[Auth] Google demo: signed in as ${user.email}');
  }

  /// Optional demo signup that appends to in-memory mock list
  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    debugPrint('[Auth] signUp(first:$firstName, last:$lastName, email:$email)');
    final exists = mockUsers.any((u) => u.email.toLowerCase() == email.toLowerCase());
    if (exists) {
      debugPrint('[Auth] Email already exists.');
      return false;
    }
    final nextId = (mockUsers.map((u) => u.id).fold<int>(0, (a, b) => a > b ? a : b)) + 1;
    final newUser = User(
      id: nextId,
      firstName: firstName,
      lastName: lastName,
      otherName: '',
      email: email,
      password: password,
      dateOfBirth: '',
      avatar: '',
      bio: '',
      location: '',
      address: '',
    );
    mockUsers.add(newUser);
    await LocalStorage.saveUserJson(newUser.toJsonString());
    await LocalStorage.saveAuthState(true);
    state = AuthStatus.authenticated;
    debugPrint('[Auth] Signed up & logged in as $email');
    return true;
  }
}

final authStateProvider =
StateNotifierProvider<AuthStateNotifier, AuthStatus>((ref) => AuthStateNotifier());
