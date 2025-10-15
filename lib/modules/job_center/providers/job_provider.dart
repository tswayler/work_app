// lib/modules/job_center/providers/job_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/job_center_mock_jobs.dart';
import '../models/job_model.dart'; // 👈 mock data source (List<Job>)
import 'filter_provider.dart';

class JobState {
  final Map<String, List<Job>> jobs; // grouped by category
  final bool isLoading;
  final bool hasError;

  JobState({
    required this.jobs,
    this.isLoading = false,
    this.hasError = false,
  });

  JobState copyWith({
    Map<String, List<Job>>? jobs,
    bool? isLoading,
    bool? hasError,
  }) {
    return JobState(
      jobs: jobs ?? this.jobs,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
    );
  }
}

class JobNotifier extends StateNotifier<JobState> {
  JobNotifier() : super(JobState(jobs: const {}, isLoading: true, hasError: false)) {
    fetchJobs();
  }

  /// Load from local mock "DB"
  Future<void> fetchJobs({bool simulateDelay = true}) async {
    state = state.copyWith(isLoading: true, hasError: false);
    try {
      if (simulateDelay) {
        await Future<void>.delayed(const Duration(milliseconds: 350)); // feel like network
      }

      // Use your in-app mock list
      final List<Job> allJobs = mockJobs;

      // Group by category
      final Map<String, List<Job>> groupedJobs = <String, List<Job>>{};
      for (final job in allJobs) {
        groupedJobs.putIfAbsent(job.category, () => <Job>[]).add(job);
      }

      state = JobState(jobs: groupedJobs, isLoading: false, hasError: false);
    } catch (_) {
      state = state.copyWith(isLoading: false, hasError: true);
    }
  }

  /// Optional manual refresh (still from mock)
  Future<void> refresh() => fetchJobs(simulateDelay: true);

  void addJob(String category, Job job) {
    final updatedList = <Job>[...(state.jobs[category] ?? <Job>[]), job];
    final Map<String, List<Job>> updatedJobs = {
      ...state.jobs,
      category: updatedList,
    };
    state = state.copyWith(jobs: updatedJobs);
  }

  void removeJob(String category, Job job) {
    final current = state.jobs[category];
    if (current == null) return;
    final updatedCategoryJobs = current.where((j) => j.id != job.id).toList();
    final Map<String, List<Job>> updatedJobs = {
      ...state.jobs,
      category: updatedCategoryJobs,
    };
    state = state.copyWith(jobs: updatedJobs);
  }

  List<Job> getJobsByCategory(String category) {
    return state.jobs[category] ?? <Job>[];
  }
}

final jobProvider = StateNotifierProvider<JobNotifier, JobState>((ref) {
  return JobNotifier();
});

/// Filters over the grouped jobs in state
final filteredJobsProvider = Provider<Map<String, List<Job>>>((ref) {
  final filters = ref.watch(filterProvider);
  final jobState = ref.watch(jobProvider);
  final allJobs = jobState.jobs;

  final categoryFilter = filters['category'] as String?;
  final typeFilter = filters['employmentType'] as String?;
  final locationFilter = filters['location'] as String?;
  final minSalary = filters['minSalary'] as double?;
  final maxSalary = filters['maxSalary'] as double?;

  final Map<String, List<Job>> filteredMap = {};

  for (final entry in allJobs.entries) {
    final category = entry.key;
    final jobs = entry.value.where((job) {
      final matchesCategory =
          categoryFilter == null || categoryFilter == 'All' || job.category == categoryFilter;

      final matchesType = typeFilter == null || job.type == typeFilter;

      final matchesLocation = locationFilter == null ||
          locationFilter == 'Select Location' ||
          job.location == locationFilter;

      final matchesSalary =
          (minSalary == null || job.salary >= minSalary) &&
              (maxSalary == null || job.salary <= maxSalary);

      return matchesCategory && matchesType && matchesLocation && matchesSalary;
    }).toList();

    if (jobs.isNotEmpty) {
      filteredMap[category] = jobs;
    }
  }

  return filteredMap;
});

/// Lookup a single job anywhere in the map
final jobByIdProvider = Provider.family<Job?, String>((ref, jobId) {
  final jobsMap = ref.watch(jobProvider).jobs;
  for (final jobList in jobsMap.values) {
    for (final job in jobList) {
      if (job.id == jobId) return job;
    }
  }
  return null;
});

/// ✅ Total job count extension
extension JobCountExtension on JobState {
  int get totalJobs => jobs.values.fold(0, (sum, list) => sum + list.length);
}
