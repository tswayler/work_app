import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/jobs/work_abroad_job_model.dart'; // ✅ your actual model

Future<List<WorkAbroadJobModel>> searchJobs(String query) async {
  final response = await http.get(
    Uri.parse('http://192.168.1.97:8000/api/search-jobs?q=$query'),
    headers: {'Accept': 'application/json'},
  );

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);
    if (json['success']) {
      return (json['data'] as List)
          .map((job) => WorkAbroadJobModel.fromJson(job))
          .toList();
    } else {
      return [];
    }
  } else {
    throw Exception('❌ Failed to load jobs');
  }
}
