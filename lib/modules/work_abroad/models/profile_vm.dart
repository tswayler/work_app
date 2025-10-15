import 'user_model.dart';
import 'job_seeker_extras.dart';

class ProfileVM {
  final UserModel user;
  final JobSeekerExtras? extras;

  const ProfileVM({required this.user, this.extras});

  String get fullName =>
      [user.firstName, user.lastName].where((e) => e.isNotEmpty).join(' ');

  /// helpers the UI can use directly
  String? get phone => user.phoneNumber;
  String? get email => user.email;

  // fallbacks: prefer extras->…, then user->…
  String? get passportNo => extras?.passportNo ?? user.passportNumber;
  String? get passportExpiry => extras?.passportExpDate ?? user.passportExpiry;
  String? get licenseClass => extras?.driverLicenseClass ?? user.licenseClass;
}
