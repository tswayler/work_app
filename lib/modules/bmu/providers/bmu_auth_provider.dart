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

  const BmuAuthState({this.user, this.isAuthenticated = false});

  BmuAuthState copyWith({BmuUser? user, bool? isAuthenticated}) {
    return BmuAuthState(
      user: user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

/// What happened during login
enum BmuLoginResult {
  successSkipOtp,   // user had verified OTP before
  successNeedsOtp,  // first time or OTP not yet verified
  notFound,         // YEA ID not found
  wrongPhone,       // phone mismatch
  error,            // unexpected error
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
      state = state.copyWith(user: storedUser, isAuthenticated: true);
      // hydrate profile
      ref.read(bmuProfileProvider.notifier).loadProfileByYeaId(storedUser.yeaId);
      // ignore: avoid_print
      print("🔄 Restored BMU session → ${storedUser.name}");
    } else {
      // ignore: avoid_print
      print("ℹ️ No saved BMU session found.");
    }
  }

  /// Normalize phone to '0XXXXXXXXX' for comparison
  String _normalize(String p) {
    final s = p.replaceAll(' ', '');
    if (s.startsWith('+233')) return '0${s.substring(4)}';
    if (s.startsWith('233')) return '0${s.substring(3)}';
    return s;
  }

  /// Public helper: find by YEA ID (case-insensitive, trimmed)
  BmuUser? findByYeaId(String yeaId) {
    final id = yeaId.trim().toUpperCase();
    final u = mockBmuUsers.firstWhere(
          (x) => x.yeaId.trim().toUpperCase() == id,
      orElse: () => BmuUser.empty(),
    );
    return u.id == -1 ? null : u;
  }

  /// Validate credentials and return a result. No navigation here.
  Future<BmuLoginResult> login(String yeaId, String phone) async {
    try {
      final user = findByYeaId(yeaId);
      if (user == null) return BmuLoginResult.notFound;

      final entered = _normalize(phone);
      final stored  = _normalize(user.phone);

      if (entered != stored) return BmuLoginResult.wrongPhone;

      // At this point, credentials match. Check OTP status.
      final hasOtp = await BmuLocalStorage.hasVerifiedOtp(user.id);

      // Update state + persist user only when fully authenticated
      if (hasOtp) {
        state = state.copyWith(user: user, isAuthenticated: true);
        await BmuLocalStorage.saveUser(user);
        ref.read(bmuProfileProvider.notifier).loadProfileByYeaId(user.yeaId);
        return BmuLoginResult.successSkipOtp;
      } else {
        // Not fully authenticated yet; caller should navigate to OTP screen.
        // We don't set state here so guards can still treat user as unauth’d.
        return BmuLoginResult.successNeedsOtp;
      }
    } catch (e) {
      // ignore: avoid_print
      print("🔥 BMU Login Exception → $e");
      return BmuLoginResult.error;
    }
  }

  /// Set user explicitly (e.g., after OTP success)
  Future<void> setUser(BmuUser user) async {
    state = state.copyWith(user: user, isAuthenticated: true);
    await BmuLocalStorage.saveUser(user);
    ref.read(bmuProfileProvider.notifier).loadProfileByYeaId(user.yeaId);
  }

  /// Clear session completely
  Future<void> logout() async {
    await BmuLocalStorage.clearUser();
    ref.read(bmuProfileProvider.notifier).clearProfile();
    state = const BmuAuthState();
    // ignore: avoid_print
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
