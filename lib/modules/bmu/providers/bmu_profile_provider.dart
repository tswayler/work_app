// lib/modules/bmu/providers/bmu_profile_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/bmu_user_data.dart';
import '../models/bmu_profile_model.dart';

class BmuProfileNotifier extends StateNotifier<BmuProfile?> {
  BmuProfileNotifier() : super(null);

  /// ✅ Load profile using YEA ID
  void loadProfileByYeaId(String yeaId) {
    try {
      final user = mockBmuUsers.firstWhere((u) => u.yeaId == yeaId);

      state = BmuProfile(
        id: user.id,
        yeaId: user.yeaId,
        name: user.name,
        phone: user.phone,
        department: user.department,
        role: user.role,
        profileImage: user.profileImage,
        qrCode: user.qrCode,
        logo: user.logo,
      );

      print("👤 BMU Profile loaded for ${state!.name}");
    } catch (e) {
      print("⚠️ No profile found for YEA ID: $yeaId");
      state = null; // fallback if user not found
    }
  }

  /// ✅ Clear profile on logout
  void clearProfile() {
    state = null;
    print("🧹 BMU Profile cleared");
  }
}

final bmuProfileProvider =
StateNotifierProvider<BmuProfileNotifier, BmuProfile?>(
      (ref) => BmuProfileNotifier(),
);
