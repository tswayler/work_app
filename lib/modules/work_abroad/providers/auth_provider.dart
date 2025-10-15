// lib/modules/work_abroad/providers/auth_provider.dart

import 'dart:convert';
import 'dart:io';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../models/user_model.dart';
import '../models/work_abroad_notifications.dart';
import '../presentation/screens/registration/registration_data.dart';
import '../services/work_abroad_endpoints.dart';
import 'work_abroad_user_provider.dart';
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
    // Consider user logged in if we previously set the flag AND token exists
    final hasFlag = prefs.getBool('is_logged_in') ?? false;
    final token = prefs.getString('auth_token');
    state = hasFlag && (token != null && token.isNotEmpty);
  }

  // ------------------------------------------------------------------
  // Registration (JSON + base64 files, NOT multipart)
  // ------------------------------------------------------------------
  Future<Map<String, dynamic>> register(RegistrationData data) async {
    final uri = Uri.parse(WorkAbroadEndpoints.register);

    String? _formatDate(DateTime? date) =>
        date != null ? DateFormat('yyyy-MM-dd').format(date) : null;

    String _normalizeHeightForApi(String? input) {
      if (input == null) return '';
      final txt = input.trim().toLowerCase();
      if (txt.isEmpty) return '';
      final match = RegExp(r'(\d+(\.\d+)?)').firstMatch(txt);
      if (match == null) return '';
      final numVal = double.parse(match.group(1)!);
      double meters;
      if (numVal >= 30 && numVal <= 300) {
        meters = numVal / 100.0;
      } else if (txt.contains('cm')) {
        meters = numVal / 100.0;
      } else if (txt.contains('m')) {
        meters = numVal;
      } else {
        meters = (numVal > 3.5) ? numVal / 100.0 : numVal;
      }
      if (meters < 0.5 || meters > 3.0) {
        throw Exception('height: Your height must be between 0.5m and 3m');
      }
      return meters.toStringAsFixed(2);
    }

    Future<String?> _filePathToBase64(String? path) async {
      if (path == null || path.trim().isEmpty) return null;
      final f = File(path);
      if (!f.existsSync()) return null;
      final bytes = await f.readAsBytes();
      return base64Encode(bytes);
    }

    try {
      final List<String> langs = (data.languageProficiency is List)
          ? List<String>.from(data.languageProficiency as List)
          : (data.languageProficiency is String
          ? (data.languageProficiency as String)
          .split(RegExp(r'[;,]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList()
          : <String>[]);

      final List<String> dests = (data.preferredDestinations is List)
          ? List<String>.from(data.preferredDestinations as List)
          : (data.preferredDestinations is String
          ? (data.preferredDestinations as String)
          .split(RegExp(r'[;,]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList()
          : <String>[]);

      final ghFrontB64 = await _filePathToBase64(data.frontCardPath);
      final ghBackB64 = await _filePathToBase64(data.backCardPath);
      final cvB64 = await _filePathToBase64(data.cvFilePath);

      final body = <String, dynamic>{
        'first_name': data.firstName ?? '',
        'last_name': data.lastName ?? '',
        'other_name': data.middleName ?? '',
        'ghana_card': data.ghanaCard ?? '',
        'date_of_birth': _formatDate(data.dateOfBirth) ?? '',
        'gender': data.gender ?? '',
        'nationality': data.nationality ?? '',
        'phone_number': data.phone ?? '',
        'phone_number_alt': data.altPhone ?? '',
        'email': data.email ?? '',
        'residential_address': data.residentialAddress ?? '',
        'region_id': (data.regionId?.toString() ?? ''),
        'district_id': (data.districtId?.toString() ?? ''),
        'height': _normalizeHeightForApi(data.height),
        'weight': (data.weight ?? '').toString(),
        'emerg_contact_person': data.nokFullName ?? '',
        'emg_phone_number': data.nokContact ?? '',
        'relation_ecp': data.nokRelationship ?? '',
        'driver_license_question': data.hasLicense == true ? 'Yes' : 'No',
        'driver_license_class': data.licenseClass ?? '',
        'level_of_education': data.educationLevel ?? '',
        'course_of_study': data.courseArea ?? '',
        'skill_area': data.skillArea ?? '',
        'other_skill_area': data.otherSkillArea ?? '',
        'years_of_work_experience': data.workExperienceYears ?? '',
        'english_proficiency': data.englishProficiency ?? '',
        'passport_question': data.hasPassport == true ? 'Yes' : 'No',
        'passport_no': data.passportNumber ?? '',
        'passport_exp_date': _formatDate(data.passportExpiry) ?? '',
        'pli_quetion': data.hasCriminalRecord == true ? 'Yes' : 'No',
        'pli_quetion_explanation': data.criminalRecordExplanation ?? '',

        'language_proficiency': langs,
        'prefered_work_dest': dests,
        if ((data.otherLanguageProficiency ?? '').trim().isNotEmpty)
          'other_language_proficiency': data.otherLanguageProficiency!.trim(),

        if (data.frontCardPath != null && data.frontCardPath!.isNotEmpty)
          'ghana_card_front_filename': p.basename(data.frontCardPath!),
        if (ghFrontB64 != null) 'ghana_card_front_file': ghFrontB64,

        if (data.backCardPath != null && data.backCardPath!.isNotEmpty)
          'ghana_card_back_filename': p.basename(data.backCardPath!),
        if (ghBackB64 != null) 'ghana_card_back_file': ghBackB64,

        if (data.cvFilePath != null && data.cvFilePath!.isNotEmpty)
          'cv_filename': p.basename(data.cvFilePath!),
        if (cvB64 != null) 'cv_file': cvB64,
      };

      final resp = await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      final json = _safeDecode(resp.body);

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'registered_identifier',
          data.email ?? data.phone ?? '',
        );
        await prefs.setString(
          'registration_code',
          json['registration_code']?.toString() ?? '',
        );

        return {
          'success': true,
          'message': json['message'] ?? 'Registration successful',
          'data': json,
        };
      }

      if (resp.statusCode == 422) {
        final msg = (json['message'] ?? 'Validation failed').toString();
        final firstError = (json['errors'] as Map?)?.entries.firstOrNull;
        throw Exception(
          '${firstError?.key}: ${(firstError?.value as List?)?.first ?? msg}',
        );
      }

      throw Exception(
        (json['message'] ?? 'Registration failed (${resp.statusCode})')
            .toString(),
      );
    } catch (e) {
      throw Exception('❌ Registration error: $e');
    }
  }

  // ------------------------------------------------------------------
  // Login (NO mock)
  // ------------------------------------------------------------------
  Future<bool> login(String identifier, String phone) async {
    final id = _normalizeIdentifier(identifier);
    final phoneDigits = _normalizePhone(phone);
    final body = {'identifier': id, 'password': phoneDigits};

    try {
      final resp = await http.post(
        Uri.parse(WorkAbroadEndpoints.login),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      final data = _safeDecode(resp.body);

      if (resp.statusCode == 200) {
        final token = (data['token'] ?? '').toString();
        final userJson = data['user'] as Map<String, dynamic>?;

        if (token.isEmpty || userJson == null) {
          throw Exception('Missing token or user in response.');
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        await prefs.setString('registered_identifier', identifier);
        await prefs.setString('wa_user', jsonEncode(userJson));
        await prefs.setString('auth_token', token);

        // ✅ Persist numeric user id for the applications provider.
        final uid = (userJson['id'] is int)
            ? userJson['id'] as int
            : int.tryParse('${userJson['id'] ?? ''}') ?? 0;
        if (uid > 0) {
          await prefs.setInt('wa_user_id', uid);
          await prefs.setInt('user_id', uid); // optional extra key for compatibility
        }

        state = true;

        final user = UserModel.fromJson(userJson);
        _notify(
          WorkAbroadNotification(
            id: const Uuid().v4(),
            title: 'Login Successful',
            body: 'Welcome back, ${user.firstName ?? ''} ${user.lastName ?? ''}!'.trim(),
            timestamp: DateTime.now(),
            type: WorkAbroadNotificationType.login,
          ),
        );
        return true;
      }

      if (resp.statusCode == 401) {
        throw Exception((data['message'] ?? 'Invalid credentials.').toString());
      }
      if (resp.statusCode == 422) {
        final msg = (data['message'] ?? 'The given data was invalid.').toString();
        throw Exception(_formatValidationMessage(msg, data['errors']));
      }

      throw Exception((data['message'] ?? 'Login failed').toString());
    } catch (e) {
      rethrow;
    }
  }

  // ------------------------------------------------------------------
  // Logout
  // ------------------------------------------------------------------
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    try {
      if (token != null && token.isNotEmpty) {
        await http.post(
          Uri.parse(WorkAbroadEndpoints.logout),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      }
    } catch (_) {
      // ignore network errors on logout
    }

    await prefs.clear();
    ref.invalidate(userProvider);
    state = false;

    _notify(
      WorkAbroadNotification(
        id: const Uuid().v4(),
        title: 'Logged Out',
        body: 'You have been logged out successfully.',
        timestamp: DateTime.now(),
        type: WorkAbroadNotificationType.logout,
      ),
    );
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------
  Map<String, dynamic> _safeDecode(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  String _normalizeIdentifier(String s) {
    final t = s.trim();
    if (t.contains('@')) return t.toLowerCase();
    return t;
  }

  String _normalizePhone(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

  String _formatValidationMessage(String base, dynamic errors) {
    if (errors is Map<String, dynamic>) {
      final first = errors.entries
          .map((e) => '${e.key}: ${(e.value as List?)?.first ?? ''}')
          .firstOrNull;
      if (first != null && first.toString().trim().isNotEmpty) {
        return '$base — $first';
      }
    }
    return base;
  }

  void _notify(WorkAbroadNotification n) {
    ref.read(workAbroadNotificationsProvider.notifier).addNotification(n);
  }
}
