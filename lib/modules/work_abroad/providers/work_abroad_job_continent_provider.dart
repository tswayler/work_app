// lib/modules/work_abroad/providers/work_abroad_job_continent_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job_continent_model.dart';
import '../models/work_abroad_job_model.dart';
import '../data/work_abroad_jobs_mock.dart' show mockWorkAbroadJobs;

/// Offline-only provider: builds continent list from the mock job list
final workAbroadJobContinentProvider =
Provider<AsyncValue<List<JobContinentModel>>>((ref) {
  final List<WorkAbroadJobModel> jobs = mockWorkAbroadJobs;

  // Collect unique continentId -> name
  final Map<int, String> uniques = {};
  for (final j in jobs) {
    if (j.continentId != 0) {
      uniques[j.continentId] = j.continentName ?? 'Continent ${j.continentId}';
    }
  }

  // Optional: compute jobsCount per continent
  final Map<int, int> counts = {};
  for (final j in jobs) {
    counts[j.continentId] = (counts[j.continentId] ?? 0) + 1;
  }

  final continents = uniques.entries
      .map((e) => JobContinentModel(
    id: e.key,
    name: e.value,
    jobsCount: counts[e.key],
  ))
      .toList()
    ..sort((a, b) => a.name.compareTo(b.name));

  return AsyncValue.data(continents);
});
