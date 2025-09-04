import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bmu_user_model.dart';

class BmuLocalStorage {
  static const String _userKey = 'bmu_user';
  static const String _otpBankKey = 'bmu_otp_bank';

  /// ✅ Save BMU user data locally
  static Future<void> saveUser(BmuUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toMap()));
    print("💾 User saved → ${user.name}");
  }

  /// ✅ Get saved BMU user data
  static Future<BmuUser?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final storedUser = prefs.getString(_userKey);
    if (storedUser == null) return null;
    return BmuUser.fromMap(jsonDecode(storedUser));
  }

  /// ✅ Remove stored BMU user (logout)
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    print("🗑️ BMU user data cleared");
  }

  /// ✅ Save OTP for a user (keeps max 5 users)
  static Future<void> saveUserOtp(int userId, String otp) async {
    final prefs = await SharedPreferences.getInstance();
    final otpBank = await getOtpBank();

    otpBank[userId] = otp;

    // ✅ Keep only last 5 users → remove oldest
    if (otpBank.length > 5) {
      final oldestKey = otpBank.keys.first;
      otpBank.remove(oldestKey);
    }

    await prefs.setString(_otpBankKey, jsonEncode(
      otpBank.map((key, value) => MapEntry(key.toString(), value)),
    ));

    print("🔐 OTP saved for user $userId → $otp");
  }

  /// ✅ Retrieve the OTP bank (all stored user OTPs)
  static Future<Map<int, String>> getOtpBank() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_otpBankKey);
    if (raw == null) return {};
    final Map<String, dynamic> data = jsonDecode(raw);
    return data.map((key, value) => MapEntry(int.parse(key), value));
  }

  /// ✅ Check if this user already verified OTP
  static Future<bool> hasVerifiedOtp(int userId) async {
    final otpBank = await getOtpBank();
    return otpBank.containsKey(userId);
  }

  /// ✅ Clear OTP bank (optional, useful for debugging or reset)
  static Future<void> clearOtpBank() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_otpBankKey);
    print("🗑️ Cleared all saved OTPs");
  }
}
