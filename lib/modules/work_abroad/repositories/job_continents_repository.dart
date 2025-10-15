import 'dart:convert';
import 'package:http/http.dart' as http;

import '../services/work_abroad_endpoints.dart';
import '../models/job_continent_model.dart';

class JobContinentsRepository {
  const JobContinentsRepository();

  Future<List<JobContinentModel>> fetchContinents() async {
    final resp = await http.get(
      Uri.parse(WorkAbroadEndpoints.jobContinents),
      headers: {'Accept': 'application/json'},
    );

    if (resp.statusCode != 200) {
      throw Exception('Failed to load continents (${resp.statusCode}): ${resp.body}');
    }

    final json = jsonDecode(resp.body);
    // Accept { data: [...] } or plain [...]
    final list = json is Map<String, dynamic> ? (json['data'] ?? json['continents']) : json;

    final items = (list as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((m) => JobContinentModel(
      id: (m['id'] is int) ? m['id'] : int.tryParse('${m['id']}') ?? 0,
      name: (m['name'] ?? '').toString(),
      jobsCount: (m['jobs_count'] is int)
          ? m['jobs_count']
          : int.tryParse('${m['jobs_count'] ?? ''}'),
    ))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return items;
  }
}
