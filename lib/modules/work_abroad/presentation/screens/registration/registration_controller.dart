import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:work_app/modules/work_abroad/presentation/screens/registration/registration_data.dart';
import 'package:work_app/modules/work_abroad/presentation/screens/registration/user_registration_local_storage.dart';


/// --------------------------------------------------------------
/// ✅ Provider (for global access across screens)
/// --------------------------------------------------------------
final registrationControllerProvider =
StateNotifierProvider<RegistrationController, RegistrationState>(
      (ref) => RegistrationController(),
);

/// --------------------------------------------------------------
/// ✅ RegistrationState holds both form data + current step
/// --------------------------------------------------------------
class RegistrationState {
  final RegistrationData data;
  final int currentStep; // Step index (0, 1, 2, ...)
  final bool isLoading;
  final bool isCompleted;

  const RegistrationState({
    this.data = const RegistrationData(),
    this.currentStep = 0,
    this.isLoading = false,
    this.isCompleted = false,
  });

  RegistrationState copyWith({
    RegistrationData? data,
    int? currentStep,
    bool? isLoading,
    bool? isCompleted,
  }) {
    return RegistrationState(
      data: data ?? this.data,
      currentStep: currentStep ?? this.currentStep,
      isLoading: isLoading ?? this.isLoading,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// --------------------------------------------------------------
/// ✅ Main Controller
/// --------------------------------------------------------------
class RegistrationController extends StateNotifier<RegistrationState> {
  RegistrationController() : super(const RegistrationState());

  /// -------------------------------
  /// 🔹 Update all registration data
  /// -------------------------------
  void update(RegistrationData newData) {
    state = state.copyWith(data: newData);
    saveRegistrationData(); // Auto-save on every change
  }

  /// -------------------------------
  /// 🔹 Update just one field
  /// -------------------------------
  void updateField({
    required String key,
    required dynamic value,
  }) {
    final newMap = state.data.toMap();
    newMap[key] = value;
    final updated = RegistrationData.fromMap(newMap);
    update(updated);
  }

  /// -------------------------------
  /// 🔹 Move between steps
  /// -------------------------------
  void nextStep() {
    state = state.copyWith(currentStep: state.currentStep + 1);
    saveRegistrationData();
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
      saveRegistrationData();
    }
  }

  /// -------------------------------
  /// 🔹 Check completion of a step
  /// -------------------------------
  bool isStepComplete(int step) {
    final data = state.data;
    switch (step) {
      case 0:
        return data.firstName?.isNotEmpty == true &&
            data.lastName?.isNotEmpty == true &&
            data.phone?.isNotEmpty == true &&
            data.gender?.isNotEmpty == true;
      case 1:
        return data.educationLevel?.isNotEmpty == true &&
            data.skillArea?.isNotEmpty == true;
      case 2:
        return data.agreedDeclaration == true &&
            data.agreedConsent == true;
      default:
        return false;
    }
  }

  /// -------------------------------
  /// 🔹 Mark entire registration complete
  /// -------------------------------
  void markCompleted() {
    state = state.copyWith(isCompleted: true);
    saveRegistrationData();
  }

  /// -------------------------------
  /// 🔹 Save to SharedPreferences
  /// -------------------------------
  Future<void> saveRegistrationData() async {
    await saveRegistrationToPrefs(state.data);
  }

  /// -------------------------------
  /// 🔹 Load saved registration data
  /// -------------------------------
  Future<void> loadRegistrationData() async {
    state = state.copyWith(isLoading: true);
    final saved = await getRegistrationFromPrefs();
    if (saved != null) {
      state = state.copyWith(data: saved, isLoading: false);
    } else {
      state = state.copyWith(isLoading: false);
    }
  }

  /// -------------------------------
  /// 🔹 Clear all local data
  /// -------------------------------
  Future<void> clearRegistrationData() async {
    await clearRegistrationPrefs();
    state = const RegistrationState(); // Reset everything
  }
}
