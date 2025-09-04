// lib/modules/bmu/providers/bmu_user_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bmu_user_model.dart';
import 'bmu_auth_provider.dart';

/// ✅ Provides the currently logged-in BMU user's details
final bmuUserProvider = Provider<BmuUser?>((ref) {
  final authState = ref.watch(bmuAuthProvider);
  final user = authState.user;

  if (user == null) {
    print("⚠️ No BMU user logged in → Returning null from bmuUserProvider");
    return null;
  }

  print("👤 Active BMU User: ${user.name} (${user.yeaId})");
  return user;
});
