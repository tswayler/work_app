// lib/providers/bmu_auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bmu_user_model.dart';
import '../data/bmu_user_data.dart';
import '../providers/bmu_profile_provider.dart';
import '../storage/bmu_local_storage.dart';

/// ------------------------
/// AUTH STATE
/// ------------------------
class BmuAuthState {
  final BmuUser? user;
  final bool isAuthenticated;
  final bool hydrated; // ✅ new flag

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
  successSkipOtp,
  successNeedsOtp,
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
    _loadUserFromStorage();
  }

  /// Auto-restore BMU user session on app start
  Future<void> _loadUserFromStorage() async {
    final storedUser = await BmuLocalStorage.getUser();
    if (storedUser != null) {
      state = state.copyWith(
        user: storedUser,
        isAuthenticated: true,
        hydrated: true,
      );
      ref.read(bmuProfileProvider.notifier).loadProfileByYeaId(storedUser.yeaId);
      print("🔄 Restored BMU session → ${storedUser.name}");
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

      final hasOtp = await BmuLocalStorage.hasVerifiedOtp(user.id);

      if (hasOtp) {
        state = state.copyWith(user: user, isAuthenticated: true, hydrated: true);
        await BmuLocalStorage.saveUser(user);
        ref.read(bmuProfileProvider.notifier).loadProfileByYeaId(user.yeaId);
        return BmuLoginResult.successSkipOtp;
      } else {
        return BmuLoginResult.successNeedsOtp;
      }
    } catch (e) {
      print("🔥 BMU Login Exception → $e");
      return BmuLoginResult.error;
    }
  }

  Future<void> setUser(BmuUser user) async {
    state = state.copyWith(user: user, isAuthenticated: true, hydrated: true);
    await BmuLocalStorage.saveUser(user);
    ref.read(bmuProfileProvider.notifier).loadProfileByYeaId(user.yeaId);
  }

  Future<void> logout() async {
    await BmuLocalStorage.clearUser();
    ref.read(bmuProfileProvider.notifier).clearProfile();
    state = const BmuAuthState(hydrated: true); // ✅ remains hydrated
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
