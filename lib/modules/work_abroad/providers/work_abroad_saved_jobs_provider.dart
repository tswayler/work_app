import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/jobs/work_abroad_job_model.dart';
import 'work_abroad_jobs_provider.dart';

/// ------------------------------
/// 🔹 SharedPreferences key
/// ------------------------------
const _savedJobsKey = 'saved_jobs';

/// ------------------------------
/// 🔹 Persistence Helpers
/// ------------------------------
class SavedJobsPersistence {
  static Future<Set<int>> loadSavedJobIds() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_savedJobsKey) ?? const <String>[];
    return ids.map(int.parse).toSet();
  }

  static Future<void> saveJobIds(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _savedJobsKey,
      ids.map((e) => e.toString()).toList(),
    );
  }
}

/// ------------------------------
/// 🔹 Saved IDs Notifier (loads on init)
/// ------------------------------
class SavedJobIdsNotifier extends StateNotifier<Set<int>> {
  SavedJobIdsNotifier() : super(<int>{}) {
    _load();
  }

  Future<void> _load() async {
    state = await SavedJobsPersistence.loadSavedJobIds();
  }

  Future<void> toggle(int jobId) async {
    final next = Set<int>.from(state);
    if (!next.remove(jobId)) next.add(jobId);
    state = next;
    await SavedJobsPersistence.saveJobIds(state);
  }

  Future<void> add(int jobId) async {
    if (!state.contains(jobId)) {
      state = {...state, jobId};
      await SavedJobsPersistence.saveJobIds(state);
    }
  }

  Future<void> remove(int jobId) async {
    if (state.contains(jobId)) {
      final next = Set<int>.from(state)..remove(jobId);
      state = next;
      await SavedJobsPersistence.saveJobIds(state);
    }
  }

  Future<void> clear() async {
    state = <int>{};
    await SavedJobsPersistence.saveJobIds(state);
  }
}

/// ------------------------------
/// 🔹 Providers
/// ------------------------------

/// Exposes saved IDs directly
final savedJobIdsProvider =
StateNotifierProvider<SavedJobIdsNotifier, Set<int>>(
      (ref) => SavedJobIdsNotifier(),
);

/// 🔹 Derived list of saved jobs from the current jobs payload
/// Combines persisted saved IDs with the current API data.
final savedJobsProvider = Provider<List<WorkAbroadJobModel>>((ref) {
  final savedIds = ref.watch(savedJobIdsProvider);
  final resAsync = ref.watch(workAbroadJobsProvider);

  DateTime _parseDate(WorkAbroadJobModel j) {
    DateTime? tryParse(String? s) =>
        (s == null || s.isEmpty) ? null : DateTime.tryParse(s);
    return tryParse(j.createdAt) ??
        tryParse(j.startDate) ??
        tryParse(j.approvedAt) ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  return resAsync.maybeWhen(
    data: (resp) {
      final all = resp.data.jobs;
      final saved = all.where((j) => savedIds.contains(j.id)).toList();
      // Sort newest first
      saved.sort((a, b) => _parseDate(b).compareTo(_parseDate(a)));
      return saved;
    },
    orElse: () => const <WorkAbroadJobModel>[],
  );
});

/// 🔹 Check if a specific job is saved
final isJobSavedProvider = Provider.family<bool, int>((ref, jobId) {
  final ids = ref.watch(savedJobIdsProvider);
  return ids.contains(jobId);
});

/// 🔹 Command helpers for UI (toggle/add/remove)
final toggleSavedJobProvider =
Provider.family<Future<void> Function(), int>(
      (ref, jobId) => () => ref.read(savedJobIdsProvider.notifier).toggle(jobId),
);

final addSavedJobProvider =
Provider.family<Future<void> Function(), int>(
      (ref, jobId) => () => ref.read(savedJobIdsProvider.notifier).add(jobId),
);

final removeSavedJobProvider =
Provider.family<Future<void> Function(), int>(
      (ref, jobId) => () => ref.read(savedJobIdsProvider.notifier).remove(jobId),
);
