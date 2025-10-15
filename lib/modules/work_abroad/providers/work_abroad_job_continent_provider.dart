import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/job_continent_model.dart';
import '../models/jobs/work_abroad_job_model.dart';
import '../repositories/job_continents_repository.dart';
import 'work_abroad_jobs_provider.dart'; // provides WorkAbroadJobsApiResponse

/// Repository provider for job continents
final _jobContinentsRepoProvider =
Provider<JobContinentsRepository>((ref) => const JobContinentsRepository());

/// 🔹 Derive live job counts per continent from the current jobs payload
final _continentCountsFromJobsProvider = Provider<Map<int, int>>((ref) {
  final resAsync = ref.watch(workAbroadJobsProvider);

  return resAsync.maybeWhen(
    data: (res) {
      final counts = <int, int>{};
      for (final WorkAbroadJobModel job in res.data.jobs) {
        final id = job.continentId ?? 0;
        if (id > 0) {
          counts[id] = (counts[id] ?? 0) + 1;
        }
      }
      return counts;
    },
    orElse: () => const <int, int>{},
  );
});

/// 🔹 Public provider that merges API data with live job counts
/// Priority order:
/// 1️⃣ Fetch official continent list from API
/// 2️⃣ Merge job counts from current jobs page
/// 3️⃣ Fallback: derive from job payload if API fails
final workAbroadJobContinentProvider =
FutureProvider.autoDispose<List<JobContinentModel>>((ref) async {
  final repo = ref.watch(_jobContinentsRepoProvider);
  final perPageCounts = ref.watch(_continentCountsFromJobsProvider);

  try {
    // Step 1: Fetch official continents from API
    final apiList = await repo.fetchContinents();

    // Step 2: Merge counts dynamically from job payload
    final merged = <JobContinentModel>[
      for (final c in apiList)
        JobContinentModel(
          id: c.id,
          name: c.name,
          jobsCount: perPageCounts[c.id] ?? c.jobsCount,
        ),
    ]..sort((a, b) => a.name.compareTo(b.name));

    return merged;
  } catch (err) {
    // Step 3: Fallback — build from job payload if API fails
    final resAsync = ref.watch(workAbroadJobsProvider);

    return resAsync.maybeWhen(
      data: (res) {
        final map = <int, JobContinentModel>{};

        for (final job in res.data.jobs) {
          final id = job.continentId ?? 0;
          if (id <= 0) continue;

          final name = job.continent?.name ?? 'Continent $id';
          final existing = map[id];

          map[id] = JobContinentModel(
            id: id,
            name: name,
            jobsCount: (existing?.jobsCount ?? 0) + 1,
          );
        }

        final list = map.values.toList()
          ..sort((a, b) => a.name.compareTo(b.name));

        return list;
      },
      orElse: () => <JobContinentModel>[],
    );
  }
});
