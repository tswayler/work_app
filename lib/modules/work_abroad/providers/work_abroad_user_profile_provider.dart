// lib/modules/work_abroad/providers/work_abroad_user_profile_provider.dart

import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'auth_provider.dart';

/// ✅ Reads the currently logged-in Work Abroad user
final waCurrentUserProvider = FutureProvider<UserModel?>((ref) async {
  // re-run on login/logout
  ref.watch(authProvider);

  final prefs = await SharedPreferences.getInstance();

  final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
  if (!isLoggedIn) return null;

  final raw = prefs.getString('wa_user');
  if (raw == null || raw.isEmpty) return null;

  try {
    final decoded = jsonDecode(raw);
    return UserModel.fromJson(decoded as Map<String, dynamic>);
  } catch (e) {
    print('⚠️ waCurrentUserProvider: failed to decode user JSON → $e');
    return null;
  }
});

/// 🔄 Call this after updating user profile to reload fresh data from prefs
final refreshWaUserProvider = Provider<Future<void>>((ref) {
  return () async {
    ref.invalidate(waCurrentUserProvider);
  }();
});
