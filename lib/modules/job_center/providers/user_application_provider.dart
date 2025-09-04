import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_state_notifier.dart';
import '../models/job_model.dart';
import '../providers/job_provider.dart'; // Import the job provider

class UserApplicationState {
  final bool profileVerified;
  final bool cvUploaded;
  final bool coverLetterUploaded;
  final bool personalDetailsProvided;
  final String jobId; // Store selected job ID

  UserApplicationState({
    required this.profileVerified,
    required this.cvUploaded,
    required this.coverLetterUploaded,
    required this.personalDetailsProvided,
    required this.jobId,
  });

  UserApplicationState copyWith({
    bool? profileVerified,
    bool? cvUploaded,
    bool? coverLetterUploaded,
    bool? personalDetailsProvided,
    String? jobId,
  }) {
    return UserApplicationState(
      profileVerified: profileVerified ?? this.profileVerified,
      cvUploaded: cvUploaded ?? this.cvUploaded,
      coverLetterUploaded: coverLetterUploaded ?? this.coverLetterUploaded,
      personalDetailsProvided: personalDetailsProvided ?? this.personalDetailsProvided,
      jobId: jobId ?? this.jobId,
    );
  }

  /// The application is complete if all fields are checked.
  bool get isApplicationComplete =>
      profileVerified &&
          cvUploaded &&
          coverLetterUploaded &&
          personalDetailsProvided;
}

class UserApplicationNotifier extends StateNotifier<UserApplicationState> {
  final Ref ref;

  UserApplicationNotifier(bool isAuthenticated, this.ref)
      : super(UserApplicationState(
    profileVerified: isAuthenticated,
    cvUploaded: false,
    coverLetterUploaded: false,
    personalDetailsProvided: false,
    jobId: "", // Default empty ID
  ));

  void updateJobId(String id) {
    state = state.copyWith(jobId: id);
  }

  void updateCVUploaded(bool value) {
    state = state.copyWith(cvUploaded: value);
  }

  void updateCoverLetterUploaded(bool value) {
    state = state.copyWith(coverLetterUploaded: value);
  }

  void updatePersonalDetailsProvided(bool value) {
    state = state.copyWith(personalDetailsProvided: value);
  }

  // Access the current job by jobId
  Job? get currentJob {
    // Fetch the job using the selected job ID
    return ref.watch(jobByIdProvider(state.jobId) as ProviderListenable<Job?>);  // Access job details using jobId
  }
}

final userApplicationProvider =
StateNotifierProvider<UserApplicationNotifier, UserApplicationState>((ref) {
  final isAuthenticated = ref.watch(authStateProvider) == AuthStatus.authenticated;
  return UserApplicationNotifier(isAuthenticated, ref);
});
