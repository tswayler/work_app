// lib/modules/work_abroad/providers/work_abroad_job_category_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/job_category_model.dart';
import '../models/jobs/work_abroad_job_model.dart';
import '../repositories/job_categories_repository.dart';
import 'work_abroad_jobs_provider.dart'; // provides WorkAbroadJobsApiResponse

/// Repository provider for job categories
final _jobCategoriesRepoProvider =
Provider<JobCategoriesRepository>((ref) => const JobCategoriesRepository());

/// 🔹 Derive job counts per category from the latest jobs payload.
/// Used to show how many jobs per category are currently visible in pagination.
final _categoryCountsFromJobsProvider = Provider<Map<int, int>>((ref) {
  final resAsync = ref.watch(workAbroadJobsProvider);

  return resAsync.maybeWhen(
    data: (res) {
      final counts = <int, int>{};
      for (final WorkAbroadJobModel job in res.data.jobs) {
        final id = job.categoryId ?? 0;
        if (id > 0) {
          counts[id] = (counts[id] ?? 0) + 1;
        }
      }
      return counts;
    },
    orElse: () => const <int, int>{},
  );
});

/// 🔹 Fetch and merge job categories with dynamic counts.
/// Priority:
/// 1️⃣ API response (official category names)
/// 2️⃣ Merge per-page counts from jobs payload
/// 3️⃣ Fallback — derive from current jobs payload if API fails
final workAbroadJobCategoryProvider =
FutureProvider.autoDispose<List<JobCategoryModel>>((ref) async {
  final repo = ref.watch(_jobCategoriesRepoProvider);
  final perPageCounts = ref.watch(_categoryCountsFromJobsProvider);

  try {
    // Step 1: Fetch official categories from API
    final apiList = await repo.fetchCategories();

    // Step 2: Merge live counts from jobs payload
    final merged = <JobCategoryModel>[
      for (final c in apiList)
        JobCategoryModel(
          id: c.id,
          name: c.name,
          jobsCount: perPageCounts[c.id] ?? c.jobsCount,
        ),
    ]..sort((a, b) => a.name.compareTo(b.name));

    return merged;
  } catch (err) {
    // Step 3: Fallback — derive unique categories from loaded jobs
    final resAsync = ref.watch(workAbroadJobsProvider);

    return resAsync.maybeWhen(
      data: (res) {
        final derived = <int, JobCategoryModel>{};

        for (final job in res.data.jobs) {
          final id = job.categoryId ?? 0;
          if (id <= 0) continue;

          final name = job.category?.name ?? 'Category $id';
          final existing = derived[id];

          derived[id] = JobCategoryModel(
            id: id,
            name: name,
            jobsCount: (existing?.jobsCount ?? 0) + 1,
          );
        }

        final list = derived.values.toList()
          ..sort((a, b) => a.name.compareTo(b.name));

        return list;
      },
      orElse: () => <JobCategoryModel>[],
    );
  }
});
