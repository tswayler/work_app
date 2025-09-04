import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'registration_data.dart';

const _registrationKey = 'user_registration_data';

/// Save full registration data as JSON
Future<void> saveRegistrationToPrefs(RegistrationData data) async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = jsonEncode(data.toMap());
  await prefs.setString(_registrationKey, jsonString);
}

/// Retrieve saved registration data
Future<RegistrationData?> getRegistrationFromPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = prefs.getString(_registrationKey);
  if (jsonString == null) return null;
  final map = jsonDecode(jsonString);
  return RegistrationData.fromMap(Map<String, dynamic>.from(map));
}

/// Clear saved registration data
Future<void> clearRegistrationPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_registrationKey);
}

/// Get only the saved registration code
Future<String?> getSavedRegistrationCode() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = prefs.getString(_registrationKey);
  if (jsonString == null) return null;
  final map = jsonDecode(jsonString);
  return map['registrationCode'] as String?;
}

/// Get only the saved email or phone
Future<String?> getSavedEmailOrPhone() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = prefs.getString(_registrationKey);
  if (jsonString == null) return null;
  final map = jsonDecode(jsonString);
  return map['emailOrPhone'] as String?;
}

/// Get login credentials (email/phone and registration code)
Future<Map<String, String>> getSavedLoginCredentials() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = prefs.getString(_registrationKey);
  if (jsonString == null) return {'emailOrPhone': '', 'registrationCode': ''};
  final map = jsonDecode(jsonString);
  return {
    'emailOrPhone': map['emailOrPhone'] ?? '',
    'registrationCode': map['registrationCode'] ?? '',
  };
}
