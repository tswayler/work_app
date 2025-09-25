// lib/modules/bmu/providers/bmu_auth_provider.dart
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/bmu_user_model.dart';
import '../data/bmu_user_data.dart';
import 'bmu_profile_provider.dart';
import '../storage/bmu_local_storage.dart';

/// ------------------------
/// AUTH STATE
/// ------------------------
class BmuAuthState {
  final BmuUser? user;
  final bool isAuthenticated;
  final bool hydrated; // ✅ tells UI if prefs have been checked

  const BmuAuthState({
    this.user,
    this.isAuthenticated = false,
    this.hydrated = false,
  });

  BmuAuthState copyWith({
    BmuUser? user,
    bool? isAuthenticated,
    bool? hydrated,
  }) {
    return BmuAuthState(
      user: user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      hydrated: hydrated ?? this.hydrated,
    );
  }
}

/// What happened during login
enum BmuLoginResult {
  success,
  notFound,
  wrongPhone,
  error,
}

/// ------------------------
/// AUTH NOTIFIER
/// ------------------------
class BmuAuthNotifier extends StateNotifier<BmuAuthState> {
  final Ref ref;

  BmuAuthNotifier(this.ref) : super(const BmuAuthState()) {
    _loadUserFromPrefs();
  }

  /// 🔹 Restore BMU session on app start
  Future<void> _loadUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('bmu_user');
    if (raw != null) {
      try {
        final user = BmuUser.fromMap(jsonDecode(raw));
        state = state.copyWith(user: user, isAuthenticated: true, hydrated: true);
        ref.read(bmuProfileProvider.notifier).loadProfileByYeaId(user.yeaId);
        print("🔄 Restored BMU session → ${user.name}");
        print("📂 Restored BMU user JSON: $raw");
      } catch (e) {
        print("❌ Failed to decode BMU user JSON: $e");
        state = state.copyWith(hydrated: true);
      }
    } else {
      state = state.copyWith(hydrated: true); // ✅ hydrated but unauthenticated
      print("ℹ️ No saved BMU session found.");
    }
  }

  String _normalize(String p) {
    final s = p.replaceAll(' ', '');
    if (s.startsWith('+233')) return '0${s.substring(4)}';
    if (s.startsWith('233')) return '0${s.substring(3)}';
    return s;
  }

  BmuUser? findByYeaId(String yeaId) {
    final id = yeaId.trim().toUpperCase();
    final u = mockBmuUsers.firstWhere(
          (x) => x.yeaId.trim().toUpperCase() == id,
      orElse: () => BmuUser.empty(),
    );
    return u.id == -1 ? null : u;
  }

  Future<BmuLoginResult> login(String yeaId, String phone) async {
    try {
      final user = findByYeaId(yeaId);
      if (user == null) return BmuLoginResult.notFound;

      final entered = _normalize(phone);
      final stored = _normalize(user.phone);

      if (entered != stored) return BmuLoginResult.wrongPhone;

      // ✅ Always persist user after successful login
      await _setUser(user);
      print("✅ BMU user saved → ${user.name}");
      return BmuLoginResult.success;
    } catch (e) {
      print("🔥 BMU Login Exception → $e");
      return BmuLoginResult.error;
    }
  }

  Future<void> _setUser(BmuUser user) async {
    state = state.copyWith(user: user, isAuthenticated: true, hydrated: true);
    ref.read(bmuProfileProvider.notifier).loadProfileByYeaId(user.yeaId);

    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(user.toMap());
    await prefs.setString('bmu_user', encoded);
    await prefs.setBool('bmu_logged_in', true);

    print("💾 Saved BMU user JSON: $encoded");
  }

  Future<void> setUser(BmuUser user) async {
    await _setUser(user);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('bmu_user');
    await prefs.setBool('bmu_logged_in', false);

    ref.read(bmuProfileProvider.notifier).clearProfile();
    state = const BmuAuthState(hydrated: true);

    print("👋 BMU User logged out & session cleared.");
  }
}

/// ------------------------
/// PROVIDER
/// ------------------------
final bmuAuthProvider =
StateNotifierProvider<BmuAuthNotifier, BmuAuthState>((ref) {
  return BmuAuthNotifier(ref);
});
