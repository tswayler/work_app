import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart'; // ✅ for unique IDs

import '../models/user_model.dart';
import '../models/work_abroad_notifications.dart';
import '../presentation/screens/registration/registration_data.dart';
import '../services/work_abroad_endpoints.dart';
import 'work_abroad_user_provider.dart';
import '../data/mock_users.dart';

// ✅ import notification model & provider

import 'work_abroad_notifications_provider.dart';

final authProvider = StateNotifierProvider<AuthController, bool>(
      (ref) => AuthController(ref),
);

class AuthController extends StateNotifier<bool> {
  final Ref ref;
  AuthController(this.ref) : super(false) {
    _loadLoginState();
  }

  Future<void> _loadLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('is_logged_in') ?? false;
  }

  // ------------------------------
  // Registration (API)
  // ------------------------------
  Future<Map<String, dynamic>> register(RegistrationData data) async {
    try {
      final Map<String, dynamic> payload = {
        'first_name': data.firstName,
        'last_name': data.lastName,
        'middle_name': data.middleName,
        'date_of_birth': data.dateOfBirth?.toIso8601String(),
        'gender': data.gender,
        'height': data.height,
        'weight': data.weight,
        'nationality': data.nationality,
        'region': data.region,
        'district': data.district,
        'ghana_card_number': data.idNumber,
        'email': data.email,
        'phone': data.phone,
        'alt_phone': data.altPhone,
        'residential_address': data.residentialAddress,
        'nok_full_name': data.nokFullName,
        'nok_relationship': data.nokRelationship,
        'nok_contact': data.nokContact,
        'education_level': data.educationLevel,
        'course_area': data.courseArea,
        'skill_area': data.skillArea,
        'work_experience_years': data.workExperienceYears,
        'has_license': data.hasLicense,
        'license_class': data.licenseClass,
        'english_proficiency': data.englishProficiency,
        'french_proficiency': data.frenchProficiency,
        'arabic_proficiency': data.arabicProficiency,
        'other_language_proficiency': data.otherLanguageProficiency,
        'has_passport': data.hasPassport,
        'passport_number': data.passportNumber,
        'passport_expiry': data.passportExpiry?.toIso8601String(),
        'preferred_destinations': data.preferredDestinations,
        'cv_file_path': data.cvFilePath,
        'has_criminal_record': data.hasCriminalRecord,
        'criminal_record_explanation': data.criminalRecordExplanation,
        'agreed_declaration': data.agreedDeclaration,
        'agreed_consent': data.agreedConsent,
      };

      final response = await http.post(
        Uri.parse(WorkAbroadEndpoints.register),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('registered_identifier', data.email ?? data.phone ?? '');
        await prefs.setString('registration_code', responseData['registration_code']);
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Registration failed');
      }
    } catch (e) {
      throw Exception('❌ Registration error: $e');
    }
  }

  // ------------------------------
  // Login (mock users)
  // ------------------------------
  Future<bool> login(String identifier, String password) async {
    final idNorm = _n(identifier);
    final pwdNorm = _n(password);

    UserModel? user = mockUsers.firstWhereOrNull(
          (u) => _n(u.registrationCode) == idNorm,
    );

    if (user != null) {
      final phoneOK = pwdNorm == _n(user.phoneNumber);
      final emailOK = pwdNorm == _n(user.email);
      if (!phoneOK && !emailOK) return false;
    } else {
      user = mockUsers.firstWhereOrNull(
            (u) => _n(u.email) == idNorm || _n(u.phoneNumber) == idNorm,
      );
      if (user == null) return false;

      final regOK = pwdNorm == _n(user.registrationCode);
      if (!regOK) return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('registered_identifier', identifier);
    await prefs.setString('wa_user', jsonEncode(user.toJson()));
    await prefs.setString('auth_token', 'mock-token-${user.id ?? 0}');

    state = true;

    // ✅ Add login notification
    final notification = WorkAbroadNotification(
      id: const Uuid().v4(),
      title: "Login Successful",
      body: "Welcome back, ${user.firstName} ${user.lastName}!",
      timestamp: DateTime.now(),
      type: WorkAbroadNotificationType.login,
    );
    ref.read(workAbroadNotificationsProvider.notifier).addNotification(notification);

    return true;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    try {
      if (token != null) {
        await http.post(
          Uri.parse('${WorkAbroadEndpoints.baseUrl}/logout'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      }
    } catch (_) {
      // ignore errors in mock mode
    }

    await prefs.setBool('is_logged_in', false);
    await prefs.remove('auth_token');
    await prefs.remove('registered_identifier');
    await prefs.remove('registration_code');
    await prefs.remove('wa_user');

    ref.invalidate(userProvider);
    state = false;

    // ✅ Add logout notification
    final notification = WorkAbroadNotification(
      id: const Uuid().v4(),
      title: "Logged Out",
      body: "You have been logged out successfully.",
      timestamp: DateTime.now(),
      type: WorkAbroadNotificationType.logout,
    );
    ref.read(workAbroadNotificationsProvider.notifier).addNotification(notification);
  }

  Future<String?> getLoggedInIdentifier() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('registered_identifier');
  }

  Future<UserModel?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('wa_user');
    if (raw != null) {
      return UserModel.fromJson(jsonDecode(raw));
    }
    return null;
  }
}

/// Normalize strings
String _n(String? s) {
  if (s == null) return '';
  final t = s.trim().toLowerCase();
  final digits = RegExp(r'\d+').allMatches(t).map((m) => m.group(0)!).join();
  if (digits.length >= 6) return digits;
  return t;
}
