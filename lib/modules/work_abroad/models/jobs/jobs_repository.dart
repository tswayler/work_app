// lib/modules/work_abroad/models/jobs/jobs_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../services/work_abroad_endpoints.dart';
import 'jobs_api_response.dart';

/// Repository responsible for fetching job data from WorkAbroad API.
/// Uses the public `/api/jobs/...` endpoints.
class JobsRepository {
  const JobsRepository();

  // ------------------------------------------------------------
  // 1) Fetch all jobs with filters (base /api/jobs)
  // ------------------------------------------------------------
  Future<WorkAbroadJobsApiResponse> fetchJobs({
    int? page,
    int? perPage,
    int? countryId,
    int? categoryId,
    int? continentId,
    String? gender,
    String? search,
  }) async {
    final uri = WorkAbroadEndpoints.jobsUri(
      page: page,
      perPage: perPage,
      countryId: countryId,
      categoryId: categoryId,
      continentId: continentId,
      gender: gender,
      search: search,
    );
    final response = await http.get(uri);
    return _handleResponse(response, 'fetchJobs');
  }

  // ------------------------------------------------------------
  // 2) Fetch jobs by category
  // ------------------------------------------------------------
  Future<WorkAbroadJobsApiResponse> fetchJobsByCategory(int categoryId) async {
    final url = WorkAbroadEndpoints.jobsByCategory(categoryId);
    final response = await http.get(Uri.parse(url));
    return _handleResponse(response, 'fetchJobsByCategory');
  }

  // ------------------------------------------------------------
  // 3) Fetch jobs by continent
  // ------------------------------------------------------------
  Future<WorkAbroadJobsApiResponse> fetchJobsByContinent(int continentId) async {
    final url = WorkAbroadEndpoints.jobsByContinent(continentId);
    final response = await http.get(Uri.parse(url));
    return _handleResponse(response, 'fetchJobsByContinent');
  }

  // ------------------------------------------------------------
  // 4) Fetch jobs by country
  // ------------------------------------------------------------
  Future<WorkAbroadJobsApiResponse> fetchJobsByCountry(int countryId) async {
    final url = WorkAbroadEndpoints.jobsByCountry(countryId);
    final response = await http.get(Uri.parse(url));
    return _handleResponse(response, 'fetchJobsByCountry');
  }

  // ------------------------------------------------------------
  // 5) Fetch a single job detail
  // ------------------------------------------------------------
  Future<WorkAbroadJobsApiResponse> fetchJobDetail(int jobId) async {
    final url = WorkAbroadEndpoints.jobDetail(jobId);
    final response = await http.get(Uri.parse(url));
    return _handleResponse(response, 'fetchJobDetail');
  }

  // ------------------------------------------------------------
  // Shared Response Handler (tolerant to Map/List shapes)
  // ------------------------------------------------------------
  WorkAbroadJobsApiResponse _handleResponse(http.Response response, String ctx) {
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      // Top-level Map<String, dynamic>
      if (decoded is Map<String, dynamic>) {
        return WorkAbroadJobsApiResponse.fromJson(decoded);
      }

      // Top-level loosely typed Map
      if (decoded is Map) {
        return WorkAbroadJobsApiResponse.fromJson(
          Map<String, dynamic>.from(decoded as Map),
        );
      }

      // Top-level bare list → wrap into the expected envelope
      if (decoded is List) {
        return WorkAbroadJobsApiResponse.fromJson({
          'status': 200,
          'message': 'OK',
          'data': {'jobs': decoded},
        });
      }

      // Fallback empty envelope
      return WorkAbroadJobsApiResponse.fromJson({
        'status': 200,
        'message': 'OK',
        'data': {},
      });
    }

    throw Exception(
      '[$ctx] Request failed '
          '(${response.statusCode}): ${response.reasonPhrase ?? 'Unknown error'}',
    );
  }
}
