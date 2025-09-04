import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/work_abroad_endpoints.dart';


final cvControllerProvider =
StateNotifierProvider<CVController, AsyncValue<String?>>(
      (ref) => CVController(),
);

class CVController extends StateNotifier<AsyncValue<String?>> {
  CVController() : super(const AsyncValue.data(null)) {
    fetchCurrentCv();
  }

  /// ✅ Fetches current CV URL or null
  Future<void> fetchCurrentCv() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        state = const AsyncValue.data(null);
        return;
      }

      final response = await http.get(
        Uri.parse(WorkAbroadEndpoints.getCv),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        state = AsyncValue.data(decoded['cv_url']); // ✅ Laravel should return this
      } else {
        state = AsyncValue.error('Failed to load CV', StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// ✅ Uploads or updates a CV file
  Future<void> uploadCv(File file) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) throw Exception('User not logged in');

      var request = http.MultipartRequest('POST', Uri.parse(WorkAbroadEndpoints.uploadCv));
      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(await http.MultipartFile.fromPath('cv', file.path));

      final response = await request.send();

      if (response.statusCode == 200) {
        fetchCurrentCv(); // ✅ Refresh after upload
      } else {
        throw Exception('Failed to upload CV (Status: ${response.statusCode})');
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// ✅ Deletes the user’s CV
  Future<void> deleteCv() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) throw Exception('User not logged in');

      final response = await http.delete(
        Uri.parse(WorkAbroadEndpoints.deleteCv),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        state = const AsyncValue.data(null); // ✅ Clear from state
      } else {
        throw Exception('Failed to delete CV');
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
