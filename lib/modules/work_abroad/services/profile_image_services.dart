import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/work_abroad_user_provider.dart';
import '../services/work_abroad_endpoints.dart';


Future<void> uploadProfileImage(BuildContext context, WidgetRef ref) async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
  if (pickedFile == null) return;

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('auth_token');
  if (token == null) return;

  try {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(WorkAbroadEndpoints.uploadProfileImage),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(await http.MultipartFile.fromPath('profile_image', pickedFile.path));

    final response = await request.send();

    if (response.statusCode == 200) {
      ref.invalidate(userProvider); // ✅ Refresh user data
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Profile image uploaded')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Upload failed')),
      );
    }
  } catch (e) {
    debugPrint('Upload error: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('❌ Something went wrong')),
    );
  }
}

Future<void> deleteProfileImage(BuildContext context, WidgetRef ref) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('auth_token');
  if (token == null) return;

  try {
    final response = await http.delete(
      Uri.parse(WorkAbroadEndpoints.deleteProfileImage),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      ref.invalidate(userProvider); // ✅ Refresh user data
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Profile image deleted')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Failed to delete image')),
      );
    }
  } catch (e) {
    debugPrint('Delete error: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('❌ Something went wrong')),
    );
  }
}
