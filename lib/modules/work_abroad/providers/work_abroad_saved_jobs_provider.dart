// lib/modules/work_abroad/providers/work_abroad_saved_jobs_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/work_abroad_job_model.dart';
import 'work_abroad_jobs_provider.dart';

/// Key for persisting saved jobs in SharedPreferences
const _savedJobsKey = 'saved_jobs';

/// ✅ Derived provider that gives a list of saved jobs
/// It reads from the WorkAbroadJobsController’s state (savedIds + jobs list).
final savedJobsProvider = Provider<List<WorkAbroadJobModel>>((ref) {
  final asyncState = ref.watch(workAbroadJobsControllerProvider);

  return asyncState.maybeWhen(
    data: (s) {
      return s.all
          .where((job) => s.savedIds.contains(job.id))
          .toList()
        ..sort((a, b) => b.postedDate.compareTo(a.postedDate)); // newest first
    },
    orElse: () => [],
  );
});

/// ✅ Helper to check if a specific job is saved
final isJobSavedProvider = Provider.family<bool, int>((ref, jobId) {
  final asyncState = ref.watch(workAbroadJobsControllerProvider);
  return asyncState.maybeWhen(
    data: (s) => s.savedIds.contains(jobId),
    orElse: () => false,
  );
});

/// ✅ Persistence helper class
class SavedJobsPersistence {
  /// Load saved job IDs from storage
  static Future<Set<int>> loadSavedJobIds() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_savedJobsKey) ?? [];
    return ids.map(int.parse).toSet();
  }

  /// Save job IDs to storage
  static Future<void> saveJobIds(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _savedJobsKey,
      ids.map((e) => e.toString()).toList(),
    );
  }
}
