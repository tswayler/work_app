// lib/modules/work_abroad/providers/work_abroad_user_provider.dart

import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// ✅ Reads the logged-in user data (from SharedPreferences)
/// Saved by AuthController.login()
final userProvider = FutureProvider<UserModel?>((ref) async {
  final prefs = await SharedPreferences.getInstance();

  // Check if user is logged in
  final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
  if (!isLoggedIn) return null;

  // Read user data (saved as JSON string)
  final userJson = prefs.getString('wa_user');
  if (userJson == null || userJson.isEmpty) return null;

  try {
    final map = jsonDecode(userJson) as Map<String, dynamic>;
    return UserModel.fromJson(map);
  } catch (e) {
    print('⚠️ Failed to decode stored user: $e');
    return null;
  }
});

/// Call this to refresh user data (e.g., after profile update)
final refreshUserProvider = Provider<Future<void>>((ref) {
  return () async {
    ref.invalidate(userProvider);
  }();
});

/// Clears user session manually (used by logout)
final clearUserProvider = Provider<Future<void>>((ref) {
  return () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('wa_user');
    await prefs.setBool('is_logged_in', false);
    await prefs.remove('auth_token');
    ref.invalidate(userProvider);
  }();
});
