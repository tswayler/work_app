import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'registration_data.dart';
import 'user_registration_local_storage.dart';

// Controller Provider
final registrationControllerProvider =
StateNotifierProvider<RegistrationController, RegistrationData>(
      (ref) => RegistrationController(),
);

// Controller
class RegistrationController extends StateNotifier<RegistrationData> {
  RegistrationController() : super(const RegistrationData());

  void update(RegistrationData newData) {
    state = newData;
    saveRegistrationData(); // auto-save on every update
  }

  // ✅ 1. Save to SharedPreferences
  Future<void> saveRegistrationData() async {
    await saveRegistrationToPrefs(state);
  }

  // ✅ 2. Load from SharedPreferences
  Future<void> loadRegistrationData() async {
    final saved = await getRegistrationFromPrefs();
    if (saved != null) {
      state = saved;
    }
  }

  // ✅ 3. Clear SharedPreferences and state
  Future<void> clearRegistrationData() async {
    await clearRegistrationPrefs();
    state = const RegistrationData();
  }
}
