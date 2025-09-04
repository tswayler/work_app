import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/job_application.dart';
import 'user_provider.dart';

final userAppliedJobsProvider = FutureProvider<List<JobApplication>>((ref) async {
  final user = await ref.watch(userProvider.future);

  final url = Uri.parse(
    'http://10.0.2.2/flutter_api/api/get_user_applications.php?user_id=${user.id}',
  );

  final response = await http.get(url);

  debugPrint("🧾 Response status: ${response.statusCode}");
  debugPrint("🧾 Raw body: ${response.body}");

  if (response.statusCode == 200) {
    try {
      final List<dynamic> jsonList = jsonDecode(response.body);

      return jsonList
          .map((jsonItem) => JobApplication.fromJson(jsonItem))
          .toList();
    } catch (e) {
      debugPrint("❌ JSON decode error: $e");
      throw Exception("Failed to parse job applications");
    }
  } else {
    throw Exception("Failed to load job applications: ${response.statusCode}");
  }
});
