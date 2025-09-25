// lib/modules/work_abroad/providers/work_abroad_jobs_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/work_abroad_job_model.dart';
import '../data/work_abroad_jobs_mock.dart' show mockWorkAbroadJobs;

/// ------------------------------
/// UI state for list screens
/// ------------------------------
class WorkAbroadJobsState {
  final List<WorkAbroadJobModel> all;
  final String query;
  final Set<int> savedIds;

  const WorkAbroadJobsState({
    required this.all,
    this.query = '',
    this.savedIds = const {},
  });

  WorkAbroadJobsState copyWith({
    List<WorkAbroadJobModel>? all,
    String? query,
    Set<int>? savedIds,
  }) {
    return WorkAbroadJobsState(
      all: all ?? this.all,
      query: query ?? this.query,
      savedIds: savedIds ?? this.savedIds,
    );
  }

  List<WorkAbroadJobModel> get visible {
    Iterable<WorkAbroadJobModel> list = all;

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      list = list.where((j) =>
      j.title.toLowerCase().contains(q) ||
          j.companyName.toLowerCase().contains(q) ||
          j.country.toLowerCase().contains(q) ||
          (j.region ?? '').toLowerCase().contains(q) ||
          (j.categoryName ?? '').toLowerCase().contains(q) ||
          (j.continentName ?? '').toLowerCase().contains(q));
    }

    final out = list.toList()
      ..sort((a, b) => b.postedDate.compareTo(a.postedDate)); // newest first
    return out;
  }
}

/// ------------------------------
/// Controller (Async) for main jobs list
/// ------------------------------
class WorkAbroadJobsController extends AsyncNotifier<WorkAbroadJobsState> {
  static const _savedJobsKey = 'saved_jobs';

  @override
  Future<WorkAbroadJobsState> build() async {
    // 🔌 Offline: load jobs from mock
    final jobs = mockWorkAbroadJobs;

    // ✅ Load persisted saved IDs
    final prefs = await SharedPreferences.getInstance();
    final savedIds = prefs.getStringList(_savedJobsKey)?.map(int.parse).toSet() ?? {};

    return WorkAbroadJobsState(
      all: jobs,
      query: '',
      savedIds: savedIds,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final current = state.valueOrNull;
      final prefs = await SharedPreferences.getInstance();
      final savedIds = prefs.getStringList(_savedJobsKey)?.map(int.parse).toSet() ?? {};
      return WorkAbroadJobsState(
        all: mockWorkAbroadJobs,
        query: current?.query ?? '',
        savedIds: savedIds,
      );
    });
  }

  void setQuery(String q) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(query: q));
  }

  void clearQuery() => setQuery('');

  Future<void> toggleSaved(int id) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final saved = Set<int>.from(current.savedIds);
    if (!saved.add(id)) {
      saved.remove(id);
    }

    // ✅ Update state
    final newState = current.copyWith(savedIds: saved);
    state = AsyncData(newState);

    // ✅ Persist to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _savedJobsKey,
      saved.map((e) => e.toString()).toList(),
    );
  }
}

/// Public controller your UI should watch
final workAbroadJobsControllerProvider =
AsyncNotifierProvider<WorkAbroadJobsController, WorkAbroadJobsState>(
      () => WorkAbroadJobsController(),
);

/// ------------------------------
/// Focused selectors
/// ------------------------------

/// Global count (used in banners, chips, etc.)
final jobCountProvider = FutureProvider<int>((ref) {
  final jobs = ref.watch(workAbroadJobsProvider);
  return jobs.length;
});

/// All jobs (raw) – preserved symbol for compatibility
final workAbroadJobsProvider = Provider<List<WorkAbroadJobModel>>((ref) {
  final asyncState = ref.watch(workAbroadJobsControllerProvider);
  return asyncState.maybeWhen(
    data: (s) => s.all,
    orElse: () => mockWorkAbroadJobs,
  );
});

/// Jobs by CATEGORY
final jobsByCategoryProvider =
Provider.family<List<WorkAbroadJobModel>, int>((ref, categoryId) {
  final jobs = ref.watch(workAbroadJobsProvider);
  return jobs.where((j) => j.categoryId == categoryId).toList()
    ..sort((a, b) => b.postedDate.compareTo(a.postedDate));
});

/// Jobs by CONTINENT
final jobsByContinentProvider =
Provider.family<List<WorkAbroadJobModel>, int>((ref, continentId) {
  final jobs = ref.watch(workAbroadJobsProvider);
  return jobs.where((j) => j.continentId == continentId).toList()
    ..sort((a, b) => b.postedDate.compareTo(a.postedDate));
});

/// Single Job by ID
final singleJobProvider =
Provider.family<WorkAbroadJobModel?, int>((ref, jobId) {
  final jobs = ref.watch(workAbroadJobsProvider);
  try {
    return jobs.firstWhere((j) => j.id == jobId);
  } catch (_) {
    return null;
  }
});
