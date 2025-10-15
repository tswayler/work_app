// lib/providers/work_abroad_applications_provider.dart
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/job_application.dart';
import '../models/notification.dart';
import 'notification_provider.dart';
import 'user_provider.dart';

final appliedJobsProvider = StateNotifierProvider<AppliedJobsNotifier, List<JobApplication>>(
      (ref) => AppliedJobsNotifier(ref),
);

class AppliedJobsNotifier extends StateNotifier<List<JobApplication>> {
  final Ref ref;

  AppliedJobsNotifier(this.ref) : super([]);

  bool isJobApplied(String jobId) {
    return state.any((app) => app.id == jobId);
  }

  Future<void> addApplication(JobApplication application) async {
    if (!isJobApplied(application.id)) {
      // 1. Update local state
      state = [...state, application];

      // 2. Add notification
      ref.read(notificationProvider.notifier).addNotification(
        AppNotification(
          id: const Uuid().v4(),
          title: 'Application Submitted',
          body: 'You just applied for ${application.title} at ${application.company}',
          timestamp: DateTime.now(),
          type: NotificationType.jobApplication,
          jobId: application.id,
        ),
      );

      // 3. Send to backend
      try {
        final user = ref.read(userProvider).asData?.value;
        if (user == null) return;

        final response = await http.post(
          Uri.parse('http://10.0.2.2/flutter_api/api/submit_job_application.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'user_id': user.id,
            'job_id': application.id,
            'job_title': application.title,
            'company_name': application.company,
            'location': application.location,
            'salary': application.salary,
            'highlights': application.highlights,
            'status': application.status,
            'applied_date': application.appliedDate.toIso8601String(),
          }),
        );

        if (response.statusCode != 200) {
          debugPrint('❌ Backend error: ${response.body}');
        }
      } catch (e) {
        debugPrint('❌ HTTP exception: $e');
      }
    }
  }

  void removeApplication(String jobId) {
    state = state.where((app) => app.id != jobId).toList();
  }

  void updateJobAppliedStatus(String jobId, bool isApplied) {
    if (isApplied) {
      addApplication(
        JobApplication(
          id: jobId,
          title: '',
          company: '',
          status: 'Applied',
          appliedDate: DateTime.now(),
          location: '',
          salary: 0.0,  // provide a default salary value, e.g., 0.0
          highlights: [],
        ),
      );

    } else {
      removeApplication(jobId);
    }
  }
}
