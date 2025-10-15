// lib/modules/work_abroad/models/applications/applications_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/work_abroad_endpoints.dart';

class ApplicationsRepository {
  const ApplicationsRepository();

  Future<http.Response> applyToJob({
    required int jobId,
    required String token,
  }) {
    return http.post(
      WorkAbroadEndpoints.applyToJobUri(),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', // 🔐 important
      },
      body: jsonEncode({'job_id': jobId}),
    );
  }

  Future<http.Response> myApplications({required String token}) {
    return http.get(
      WorkAbroadEndpoints.myApplicationsUri(),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }
}
