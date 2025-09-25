import 'dart:convert';

class User {
  final int id;
  final String firstName;
  final String lastName;
  final String otherName;
  final String email;
  final String password;
  final String dateOfBirth;
  final String avatar;
  final String bio;
  final String location;
  final String address;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.otherName,
    required this.email,
    required this.password,
    required this.dateOfBirth,
    required this.avatar,
    required this.bio,
    required this.location,
    required this.address,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.tryParse(json['id'].toString()) ?? 0,
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      otherName: json['other_name'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      dateOfBirth: json['date_of_birth'] ?? '',
      avatar: json['avatar'] ?? '',
      bio: json['bio'] ?? '',
      location: json['location'] ?? '',
      address: json['address'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'other_name': otherName,
      'email': email,
      'password': password,
      'date_of_birth': dateOfBirth,
      'avatar': avatar,
      'bio': bio,
      'location': location,
      'address': address,
    };
  }

  /// ✅ Convert to JSON string for storage
  String toJsonString() {
    return jsonEncode(toMap());
  }

  /// ✅ Convert JSON string back to User
  factory User.fromJsonString(String raw) {
    final Map<String, dynamic> map = jsonDecode(raw);
    return User.fromJson(map);
  }
}
