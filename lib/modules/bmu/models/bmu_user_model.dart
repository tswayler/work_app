class BmuUser {
  final int id;
  final String yeaId;
  final String name;
  final String phone;
  final String department;
  final String role;
  final String profileImage;
  final String qrCode;
  final String logo;

  const BmuUser({
    required this.id,
    required this.yeaId,
    required this.name,
    required this.phone,
    required this.department,
    required this.role,
    required this.profileImage,
    required this.qrCode,
    required this.logo,
  });

  /// ✅ Empty user (fallback when YEA ID is invalid)
  factory BmuUser.empty() {
    return const BmuUser(
      id: -1,
      yeaId: '',
      name: '',
      phone: '',
      department: '',
      role: '',
      profileImage: '',
      qrCode: '',
      logo: '',
    );
  }

  /// ✅ Convert BmuUser → Map (for SharedPreferences)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'yeaId': yeaId,
      'name': name,
      'phone': phone,
      'department': department,
      'role': role,
      'profileImage': profileImage,
      'qrCode': qrCode,
      'logo': logo,
    };
  }

  /// ✅ Convert Map → BmuUser
  factory BmuUser.fromMap(Map<String, dynamic> map) {
    return BmuUser(
      id: map['id'] ?? -1,
      yeaId: map['yeaId'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      department: map['department'] ?? '',
      role: map['role'] ?? '',
      profileImage: map['profileImage'] ?? '',
      qrCode: map['qrCode'] ?? '',
      logo: map['logo'] ?? '',
    );
  }
}
