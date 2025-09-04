// lib/modules/work_abroad/providers/work_abroad_user_profile_provider.dart
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'auth_provider.dart';

final waCurrentUserProvider = FutureProvider<UserModel?>((ref) async {
  // re-run on login/logout
  ref.watch(authProvider);

  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString('wa_user');
  if (raw == null) return null;

  try {
    return UserModel.fromJson(jsonDecode(raw));
  } catch (_) {
    return null;
  }
});
