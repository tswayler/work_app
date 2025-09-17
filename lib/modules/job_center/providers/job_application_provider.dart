import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../config/config.dart';
import '../data/local_storage.dart';
import '../models/job_application.dart';
import '../models/notification.dart';
import 'notification_provider.dart';
import 'job_provider.dart'; // for jobByIdProvider

/// Toggle mock/local vs server mode.
/// true  = store applications locally in SharedPreferences (demo)
/// false = use your Laravel API
const bool kUseMockApplications = true;

final jobApplicationProvider =
StateNotifierProvider<JobApplicationNotifier, List<JobApplication>>(
      (ref) => JobApplicationNotifier(ref),
);

class JobApplicationNotifier extends StateNotifier<List<JobApplication>> {
  JobApplicationNotifier(this.ref) : super(const []) {
    fetchApplications();
  }

  final Ref ref;
  static const _prefsKey = 'jc_mock_applications';

  // -----------------------------
  // Public API
  // -----------------------------
  Future<void> fetchApplications() async {
    if (kUseMockApplications) {
      await _loadFromLocal();
      return;
    }
    await _fetchFromServer();
  }

  /// ✅ Now returns JobApplication
  Future<JobApplication> submitApplication({
    required String jobId,
    required String cvId,
  }) async {
    // prevent duplicates
    if (state.any((a) => a.id == jobId)) {
      debugPrint('❌ [JobApplication] Already applied: jobId=$jobId');
      throw Exception('You have already applied for this job.');
    }

    if (kUseMockApplications) {
      return await _submitLocal(jobId: jobId, cvId: cvId);
    } else {
      return await _submitToServer(jobId: jobId, cvId: cvId);
    }
  }

  void removeApplication(String id) {
    debugPrint('[JobApplication] removeApplication id=$id');
    state = state.where((app) => app.id != id).toList();
    if (kUseMockApplications) _persistToLocal();
  }

  void clearApplications() {
    debugPrint('[JobApplication] clearApplications');
    state = const [];
    if (kUseMockApplications) _persistToLocal();
  }

  List<JobApplication> get allApplications => state;

  // -----------------------------
  // Mock / Local helpers
  // -----------------------------
  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) {
        debugPrint('[JobApplication] No local applications yet.');
        state = const [];
        return;
      }

      final List<dynamic> list = jsonDecode(raw);
      final apps = list
          .whereType<Map<String, dynamic>>()
          .map(_appFromLocalJson)
          .toList();

      debugPrint('✅ [JobApplication] Loaded ${apps.length} local applications');
      state = apps;
    } catch (e) {
      debugPrint('❌ [JobApplication] Failed to load local apps: $e');
      state = const [];
    }
  }

  Future<void> _persistToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(state.map(_appToLocalJson).toList());
      await prefs.setString(_prefsKey, encoded);
      debugPrint('💾 [JobApplication] Saved ${state.length} apps locally');
    } catch (e) {
      debugPrint('❌ [JobApplication] Persist error: $e');
    }
  }

  /// ✅ Return JobApplication
  Future<JobApplication> _submitLocal({
    required String jobId,
    required String cvId,
  }) async {
    final job = ref.read(jobByIdProvider(jobId));
    if (job == null) {
      debugPrint('❌ [JobApplication] Job not found for id=$jobId');
      throw Exception('Job not found');
    }

    await Future.delayed(const Duration(milliseconds: 500));

    final app = JobApplication(
      id: job.id,
      title: job.title,
      company: job.companyName,
      status: 'Applied',
      appliedDate: DateTime.now(),
      location: job.location,
      salary: job.salary,
      highlights: job.highlights,
      cvTitle: null,
    );

    state = [...state, app];
    debugPrint('✅ [JobApplication] Stored locally: ${app.id} (${app.title})');

    await _persistToLocal();

    // 🔔 Notification
    ref.read(notificationProvider.notifier).addNotification(
      AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: "Application Submitted",
        body: "You applied for ${app.title} at ${app.company}",
        timestamp: DateTime.now(),
        type: NotificationType.jobApplication,
        jobId: app.id,
      ),
    );

    return app;
  }

  Map<String, dynamic> _appToLocalJson(JobApplication a) => {
    'id': a.id,
    'title': a.title,
    'company': a.company,
    'status': a.status,
    'appliedDate': a.appliedDate.toIso8601String(),
    'location': a.location,
    'salary': a.salary,
    'highlights': a.highlights,
  };

  JobApplication _appFromLocalJson(Map<String, dynamic> m) {
    return JobApplication(
      id: (m['id'] ?? '').toString(),
      title: (m['title'] ?? '') as String,
      company: (m['company'] ?? '') as String,
      status: (m['status'] ?? 'Applied') as String,
      appliedDate:
      DateTime.tryParse(m['appliedDate'] as String? ?? '') ?? DateTime.now(),
      location: (m['location'] ?? '') as String,
      salary: (m['salary'] is num)
          ? (m['salary'] as num).toDouble()
          : double.tryParse(m['salary']?.toString() ?? '0') ?? 0.0,
      highlights: (m['highlights'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  // -----------------------------
  // Server mode
  // -----------------------------
  Future<void> _fetchFromServer() async {
    final token = await LocalStorage.getToken();
    if (token == null) {
      debugPrint('❌ [JobApplication] No token found');
      state = const [];
      return;
    }

    final url = Uri.parse(AppConfig.listApplicationsUrl);
    debugPrint('[JobApplication] GET $url');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      debugPrint('[JobApplication] status=${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final apps = List<JobApplication>.from(
          (data as List<dynamic>).map((item) => JobApplication.fromJson(item)),
        );
        state = apps;
        debugPrint('✅ [JobApplication] Applications loaded: ${state.length}');
      } else {
        debugPrint('❌ [JobApplication] Fetch failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ [JobApplication] Error fetching: $e');
    }
  }

  /// ✅ Return JobApplication
  Future<JobApplication> _submitToServer({
    required String jobId,
    required String cvId,
  }) async {
    final token = await LocalStorage.getToken();
    if (token == null) {
      debugPrint('❌ [JobApplication] No token found');
      throw Exception('Not authenticated');
    }

    final url = Uri.parse(AppConfig.applyJobUrl);
    debugPrint('[JobApplication] POST $url body={job_id:$jobId, cv_id:$cvId}');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'job_id': jobId, 'cv_id': cvId}),
      );

      debugPrint('[JobApplication] status=${response.statusCode}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final newApp = JobApplication.fromJson(data['application']);
        state = [...state, newApp];
        debugPrint('✅ [JobApplication] Application submitted via API');

        // 🔔 Notification
        ref.read(notificationProvider.notifier).addNotification(
          AppNotification(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: "Application Submitted",
            body: "You applied for ${newApp.title} at ${newApp.company}",
            timestamp: DateTime.now(),
            type: NotificationType.jobApplication,
            jobId: newApp.id,
          ),
        );

        return newApp;
      } else {
        debugPrint('❌ [JobApplication] Apply failed: ${response.statusCode}');
        debugPrint('Response: ${response.body}');
        throw Exception('Failed to apply');
      }
    } catch (e) {
      debugPrint('❌ [JobApplication] Error submitting: $e');
      rethrow;
    }
  }
}
