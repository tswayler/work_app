import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/local_storage.dart';
import 'auth_state_notifier.dart';

class AuthHelper {
  static Future<void> handleLogout(BuildContext context, WidgetRef ref) async {
    try {
      // Clear user data
      await LocalStorage.clearUserData();

      // Update auth state
      ref.read(authStateProvider.notifier).logOut();

      // Navigate to onboarding or welcome screen via GoRouter
      if (context.mounted) {
        context.go('/'); // or use '/welcome' if that's your preferred start screen
      }
    } catch (e, stackTrace) {
      print('❌ Logout error: $e');
      print('🧱 Stack trace:\n$stackTrace');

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
