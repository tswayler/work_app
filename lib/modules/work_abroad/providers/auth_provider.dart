import 'dart:convert';
import 'package:collection/collection.dart'; // 👈 for firstWhereOrNull
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';
import '../presentation/screens/registration/registration_data.dart';
import '../services/work_abroad_endpoints.dart';
import 'work_abroad_user_provider.dart'; // still used for invalidation on logout
import '../data/mock_users.dart'; // 👈 our local, in-app users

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
  // Registration: keep using API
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
        if (response.statusCode == 422 && responseData['errors'] != null) {
          // Laravel validation errors
        }
        throw Exception(responseData['message'] ?? 'Registration failed');
      }
    } catch (e) {
      throw Exception('❌ Registration error: $e');
    }
  }

  // ------------------------------
  // Login: use mock users (local)
  // ------------------------------
  //
  // Rules (flexible, to match your description):
  // 1) If IDENTIFIER is a registration code (e.g., IJ02826725),
  //    then PASSWORD can be EITHER the user's phone OR email.
  // 2) If IDENTIFIER is an email or phone, then PASSWORD must be the user's registration code.
  //
  // Both identifier and password are normalized for comparison
  // (lowercased, trimmed; phone keeps digits only).
  Future<bool> login(String identifier, String password) async {
    final idNorm = _n(identifier);
    final pwdNorm = _n(password);

    // Try by registration code first
    UserModel? user = mockUsers.firstWhereOrNull(
          (u) => _n(u.registrationCode) == idNorm,
    );

    if (user != null) {
      final phoneOK = pwdNorm == _n(user.phoneNumber);
      final emailOK = pwdNorm == _n(user.email);

      if (!phoneOK && !emailOK) {
        // wrong password for reg-code login
        return false;
      }
    } else {
      // Try by email or phone
      user = mockUsers.firstWhereOrNull(
            (u) => _n(u.email) == idNorm || _n(u.phoneNumber) == idNorm,
      );

      if (user == null) {
        // no such user
        return false;
      }

      // For email/phone login, password must be their registration code
      final regOK = pwdNorm == _n(user.registrationCode);
      if (!regOK) return false;
    }

    // Success → persist session locally
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('registered_identifier', identifier);
    await prefs.setString('wa_user', jsonEncode(user.toJson()));

    // Optional: write a dummy token so existing code paths don't break
    await prefs.setString('auth_token', 'mock-token-${user.id ?? 0}');

    state = true;
    return true;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token'); // might be a mock token now
  }

  Future<void> logout() async {
    // No remote call needed for mock mode; still try to hit API if a token exists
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
      // ignore network errors during logout in mock mode
    }

    await prefs.setBool('is_logged_in', false);
    await prefs.remove('auth_token');
    await prefs.remove('registered_identifier');
    await prefs.remove('registration_code');
    await prefs.remove('wa_user');

    ref.invalidate(userProvider);
    state = false;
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

/// Normalize for comparison:
/// - trim
/// - lowercase
/// - if it's a phone-like string, keep digits only
String _n(String? s) {
  if (s == null) return '';
  final t = s.trim().toLowerCase();
  // crude check: if it has ≥6 digits, treat as phone and keep digits only
  final digits = RegExp(r'\d+').allMatches(t).map((m) => m.group(0)!).join();
  if (digits.length >= 6) return digits;
  return t;
}
