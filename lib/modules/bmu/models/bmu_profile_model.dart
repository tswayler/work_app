// lib/modules/bmu/models/bmu_profile_model.dart

import 'dart:convert';

class BmuProfile {
  final int id;
  final String yeaId;
  final String name;
  final String phone;
  final String department;
  final String role;
  final String profileImage;
  final String qrCode;
  final String logo;

  BmuProfile({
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

  /// ✅ Create a BmuProfile from JSON
  factory BmuProfile.fromJson(Map<String, dynamic> json) {
    return BmuProfile(
      id: json['id'] ?? 0,
      yeaId: json['yeaId'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      department: json['department'] ?? '',
      role: json['role'] ?? '',
      profileImage: json['profileImage'] ?? '',
      qrCode: json['qrCode'] ?? '',
      logo: json['logo'] ?? '',
    );
  }

  /// ✅ Convert BmuProfile to JSON
  Map<String, dynamic> toJson() {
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

  /// ✅ Encode to JSON String
  String toJsonString() => jsonEncode(toJson());

  /// ✅ Decode from JSON String
  factory BmuProfile.fromJsonString(String source) =>
      BmuProfile.fromJson(jsonDecode(source));
}
