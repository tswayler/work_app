import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_storage.dart';
import '../models/user_model.dart';

class UserNotifier extends StateNotifier<AsyncValue<User?>> {
  UserNotifier() : super(const AsyncValue.loading()) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final user = await LocalStorage.getSavedUser();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateUser(User user) async {
    try {
      await LocalStorage.saveUserJson(user.toJsonString());
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> clearUser() async {
    await LocalStorage.clearUserData();
    state = const AsyncValue.data(null);
  }
}
