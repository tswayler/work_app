// lib/modules/job_center/providers/auth_provider.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/local_storage.dart';
import '../data/job_center_mock_users.dart';
import '../models/user_model.dart';
import '../models/notification.dart';
import '../providers/notification_provider.dart';

/// ------------------------
/// AUTH STATE
/// ------------------------
class JobCenterAuthState {
  final User? user;
  final bool isAuthenticated;
  final bool hydrated;

  const JobCenterAuthState({
    this.user,
    this.isAuthenticated = false,
    this.hydrated = false,
  });

  JobCenterAuthState copyWith({
    User? user,
    bool? isAuthenticated,
    bool? hydrated,
  }) {
    return JobCenterAuthState(
      user: user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      hydrated: hydrated ?? this.hydrated,
    );
  }
}

/// ------------------------
/// STATE NOTIFIER
/// ------------------------
class JobCenterAuthNotifier extends StateNotifier<JobCenterAuthState> {
  final Ref ref;

  JobCenterAuthNotifier(this.ref) : super(const JobCenterAuthState()) {
    _loadAuthState();
  }

  /// Restore user & auth state on app start
  Future<void> _loadAuthState() async {
    try {
      final isAuthenticated = await LocalStorage.getAuthState();
      final userJson = await LocalStorage.getUserJson();

      if (isAuthenticated && userJson != null) {
        final user = User.fromJsonString(userJson);
        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          hydrated: true,
        );
        debugPrint("🔄 Restored JobCenter session → ${user.email}");
      } else {
        state = state.copyWith(hydrated: true);
        debugPrint("ℹ️ No saved JobCenter session found.");
      }
    } catch (e, st) {
      debugPrint("❌ Error restoring JobCenter auth: $e\n$st");
      state = state.copyWith(hydrated: true);
    }
  }

  /// Normalize emails
  String _normalize(String s) =>
      s.replaceAll(RegExp(r'\s+'), '').toLowerCase();

  /// Login with email + password (mock users)
  Future<bool> login(String identifier, String password) async {
    final emailNorm = _normalize(identifier);
    debugPrint('[Auth] login with "$emailNorm"');

    User? found;
    for (final u in mockUsers) {
      if (_normalize(u.email) == emailNorm) {
        found = u;
        break;
      }
    }

    if (found == null) {
      debugPrint('[Auth] No user matched email.');
      return false;
    }

    if (password != found.password) {
      debugPrint('[Auth] Password mismatch.');
      return false;
    }

    try {
      await LocalStorage.saveUserJson(found.toJsonString());
      await LocalStorage.saveAuthState(true);

      state = state.copyWith(user: found, isAuthenticated: true, hydrated: true);

      // 🔔 Notification
      ref.read(notificationProvider.notifier).addNotification(
        AppNotification(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: "Welcome back!",
          body: "Hello ${found.firstName}, you have successfully logged in.",
          timestamp: DateTime.now(),
          type: NotificationType.login,
        ),
      );

      return true;
    } catch (e, st) {
      debugPrint('[Auth] Exception persisting user: $e\n$st');
      return false;
    }
  }

  /// Logout
  Future<void> logOut() async {
    try {
      await LocalStorage.clearToken();
      await LocalStorage.clearUserData();
      await LocalStorage.saveAuthState(false);
    } catch (e, st) {
      debugPrint('[Auth] logout cleanup error: $e\n$st');
    } finally {
      state = const JobCenterAuthState(hydrated: true);
      debugPrint('[Auth] state -> guest');

      // 🔔 Notification
      ref.read(notificationProvider.notifier).addNotification(
        AppNotification(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: "Logged Out",
          body: "You have been signed out successfully.",
          timestamp: DateTime.now(),
          type: NotificationType.logout,
        ),
      );
    }
  }

  /// Demo Google sign-in
  Future<void> signInWithGoogle() async {
    final user = mockUsers.first;
    await LocalStorage.saveUserJson(user.toJsonString());
    await LocalStorage.saveAuthState(true);

    state = state.copyWith(user: user, isAuthenticated: true, hydrated: true);
    debugPrint('[Auth] Google demo signed in as ${user.email}');

    ref.read(notificationProvider.notifier).addNotification(
      AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: "Signed in with Google",
        body: "Welcome ${user.firstName}! You are now signed in.",
        timestamp: DateTime.now(),
        type: NotificationType.login,
      ),
    );
  }

  /// Signup (adds to mock users)
  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final exists = mockUsers.any(
            (u) => _normalize(u.email) == _normalize(email));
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

    state = state.copyWith(user: newUser, isAuthenticated: true, hydrated: true);
    debugPrint('[Auth] Signed up & logged in as $email');

    ref.read(notificationProvider.notifier).addNotification(
      AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: "Account Created",
        body: "Welcome $firstName! Your account has been created successfully.",
        timestamp: DateTime.now(),
        type: NotificationType.login,
      ),
    );

    return true;
  }
}

/// ------------------------
/// PROVIDER
/// ------------------------
final jobCenterAuthProvider =
StateNotifierProvider<JobCenterAuthNotifier, JobCenterAuthState>((ref) {
  return JobCenterAuthNotifier(ref);
});

/// ------------------------
/// HELPER (for UI logout)
/// ------------------------
class AuthHelper {
  static Future<void> handleLogout(BuildContext context, WidgetRef ref) async {
    try {
      await LocalStorage.clearUserData();
      await ref.read(jobCenterAuthProvider.notifier).logOut();

      if (context.mounted) {
        context.go('/'); // navigate to onboarding/welcome
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Logout error: $e');
      debugPrint('🧱 Stack trace:\n$stackTrace');

      if (context.mounted) {
        _showErrorDialog(context, "Logout failed. Please try again.");
      }
    }
  }

  static void _showErrorDialog(BuildContext context, String message) {
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text("Error"),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    }
  }
}
