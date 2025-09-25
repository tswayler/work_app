import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart' as user_model;

class LocalStorage {
  // Save authentication state
  static Future<void> saveAuthState(bool isAuthenticated) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAuthenticated', isAuthenticated);
  }

  // Get authentication state
  static Future<bool> getAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isAuthenticated') ?? false;
  }

  // Save user data (basic fields)
  static Future<void> saveUserData(
      String name, String email, String profilePicture) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
    await prefs.setString('userEmail', email);
    await prefs.setString('userProfilePicture', profilePicture);
  }

  // Get user data (basic fields)
  static Future<Map<String, String>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString('userName') ?? '',
      'email': prefs.getString('userEmail') ?? '',
      'profilePicture': prefs.getString('userProfilePicture') ??
          'assets/default_profile_picture.jpg',
    };
  }

  // Save full user JSON string
  static Future<void> saveUserJson(String userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_json', userJson);
  }

  // ✅ Get full raw user JSON string
  static Future<String?> getUserJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_json');
  }

  // Load full user from saved JSON (parsed)
  static Future<user_model.User?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('user_json');
    if (jsonString == null) return null;

    try {
      final jsonMap = jsonDecode(jsonString);
      return user_model.User.fromJson(jsonMap);
    } catch (e) {
      print("Error decoding saved user JSON: $e");
      return null;
    }
  }

  // Clear all user-related data
  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userName');
    await prefs.remove('userEmail');
    await prefs.remove('userProfilePicture');
    await prefs.remove('user_json'); // Clear full user JSON
    await prefs.remove('isAuthenticated');
  }

  // Onboarding completed status
  static Future<void> setOnboardingCompleted(bool isCompleted) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isOnboardingCompleted', isCompleted);
  }

  static Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isOnboardingCompleted') ?? false;
  }

  // Token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Profile setup check
  static Future<void> setProfileCompleted(bool isCompleted) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('profileCompleted', isCompleted);
  }

  static Future<bool> isProfileCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('profileCompleted') ?? false;
  }
}
