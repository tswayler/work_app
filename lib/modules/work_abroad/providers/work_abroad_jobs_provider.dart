// lib/modules/work_abroad/providers/work_abroad_jobs_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
/// Controller (Async) for main jobs list (OFFLINE)
/// ------------------------------
class WorkAbroadJobsController extends AsyncNotifier<WorkAbroadJobsState> {
  @override
  Future<WorkAbroadJobsState> build() async {
    // 🔌 Offline: load from in-app mock list
    return WorkAbroadJobsState(all: mockWorkAbroadJobs);
  }

  Future<void> refresh() async {
    // 🔄 Re-emit from mock (kept for API parity / pull-to-refresh UX)
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return WorkAbroadJobsState(
        all: mockWorkAbroadJobs,
        query: state.valueOrNull?.query ?? '',
        savedIds: state.valueOrNull?.savedIds ?? {},
      );
    });
  }

  void setQuery(String q) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(query: q));
  }

  void clearQuery() => setQuery('');

  void toggleSaved(int id) {
    final current = state.valueOrNull;
    if (current == null) return;
    final saved = Set<int>.from(current.savedIds);
    if (!saved.add(id)) saved.remove(id);
    state = AsyncData(current.copyWith(savedIds: saved));
  }
}

/// Public controller your UI should watch
final workAbroadJobsControllerProvider =
AsyncNotifierProvider<WorkAbroadJobsController, WorkAbroadJobsState>(
      () => WorkAbroadJobsController(),
);

/// ------------------------------
/// Focused selectors (OFFLINE)
/// ------------------------------

/// Global count (used in banners, chips, etc.)
// If you already have a Provider<List<WorkAbroadJobModel>> called workAbroadJobsProvider,
// we’ll just read it here. If not, swap the watch() line to read your list source.
final jobCountProvider = FutureProvider<int>((ref) {
  final jobs = ref.watch(workAbroadJobsProvider); // this should be List<WorkAbroadJobModel>
  return jobs.length; // FutureProvider accepts FutureOr<int>, so returning int is fine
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
/// ✅ Corrected
final singleJobProvider =
Provider.family<WorkAbroadJobModel?, int>((ref, jobId) {
  final jobs = ref.watch(workAbroadJobsProvider);
  try {
    return jobs.firstWhere((j) => j.id == jobId);
  } catch (_) {
    return null; // safe fallback
  }
});

