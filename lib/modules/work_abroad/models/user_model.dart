import 'dart:convert';

class UserModel {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String? registrationCode;
  final String? profileImage;

  final String? otherName;
  final String? gender;
  final String? nationality;
  final String? phoneNumber;

  final String? passportNumber;
  final String? passportExpiry;
  final String? licenseClass;

  UserModel({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.registrationCode,
    this.profileImage,
    this.otherName,
    this.gender,
    this.nationality,
    this.phoneNumber,
    this.passportNumber,
    this.passportExpiry,
    this.licenseClass,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      registrationCode: json['registration_code'],
      profileImage: json['profile_image_url'],
      otherName: json['other_name'],
      gender: json['gender'],
      nationality: json['nationality'],
      phoneNumber: json['phone_number'],
      passportNumber: json['passport_number'],
      passportExpiry: json['passport_expiry'],
      licenseClass: json['license_class'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'registration_code': registrationCode,
      'other_name': otherName,
      'gender': gender,
      'nationality': nationality,
      'phone_number': phoneNumber,
      'passport_number': passportNumber,
      'passport_expiry': passportExpiry,
      'license_class': licenseClass,
    };
  }

  String toRawJson() => jsonEncode(toJson());

  factory UserModel.fromRawJson(String str) =>
      UserModel.fromJson(jsonDecode(str));
}
