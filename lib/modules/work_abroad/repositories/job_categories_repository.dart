import 'dart:convert';
import 'package:http/http.dart' as http;

import '../services/work_abroad_endpoints.dart';
import '../models/job_category_model.dart';

class JobCategoriesRepository {
  const JobCategoriesRepository();

  Future<List<JobCategoryModel>> fetchCategories() async {
    final resp = await http.get(
      Uri.parse(WorkAbroadEndpoints.jobCategories),
      headers: {'Accept': 'application/json'},
    );

    if (resp.statusCode != 200) {
      throw Exception('Failed to load categories (${resp.statusCode}): ${resp.body}');
    }

    final json = jsonDecode(resp.body);
    // Accept both { data: [...] } and plain [...]
    final list = (json is Map<String, dynamic> ? (json['data'] ?? json['categories']) : json) as dynamic;

    final items = (list as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((m) => JobCategoryModel(
      id: (m['id'] is int) ? m['id'] as int : int.tryParse('${m['id']}') ?? 0,
      name: (m['name'] ?? '').toString(),
      jobsCount: (m['jobs_count'] is int)
          ? m['jobs_count'] as int
          : int.tryParse('${m['jobs_count'] ?? ''}'),
    ))
        .toList();

    items.sort((a, b) => a.name.compareTo(b.name));
    return items;
  }
}
