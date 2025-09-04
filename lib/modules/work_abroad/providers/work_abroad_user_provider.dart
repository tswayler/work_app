// lib/modules/work_abroad/providers/user_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../data/mock_users.dart'; // <-- contains `mockUsers` list

/// ✅ Reads the "current_user_id" from SharedPreferences and returns that user
///    from the in-app mockUsers list. Returns null if not "logged in".
final userProvider = FutureProvider<UserModel?>((ref) async {
  final prefs = await SharedPreferences.getInstance();

  // We use a simple local "session": an int id stored when user "logs in".
  final int? userId = prefs.getInt('current_user_id');
  if (userId == null) return null; // not logged in

  // Find the mock user by id
  try {
    return mockUsers.firstWhere((u) => u.id == userId);
  } catch (_) {
    // ID not found in mock list → treat as logged out
    return null;
  }
});

/// (Optional) simple helpers you can call from your UI / notifiers:

/// Call this to "log in" a mock user by id (persists locally).
final mockLoginByIdProvider = Provider.family<Future<void>, int>((ref, id) {
  return () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('current_user_id', id);
    // Force userProvider to refresh after login
    ref.invalidate(userProvider);
  }();
});

/// Call this to "log out" (clears local session).
final mockLogoutProvider = Provider<Future<void>>((ref) {
  return () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
    // Force userProvider to refresh after logout
    ref.invalidate(userProvider);
  }();
});
