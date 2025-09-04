// lib/modules/work_abroad/providers/work_abroad_job_category_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/job_category_model.dart';
import '../models/work_abroad_job_model.dart';
import '../data/work_abroad_jobs_mock.dart' show mockWorkAbroadJobs;

/// Offline-only provider: derives categories from the mock job list.
final workAbroadJobCategoryProvider =
Provider<AsyncValue<List<JobCategoryModel>>>((ref) {
  final List<WorkAbroadJobModel> jobs = mockWorkAbroadJobs;

  // Collect unique categoryId -> name (fallback to "Category {id}" if name is missing)
  final Map<int, String> uniqueNames = {};
  for (final j in jobs) {
    if (j.categoryId != 0) {
      uniqueNames[j.categoryId] = j.categoryName ?? 'Category ${j.categoryId}';
    }
  }

  // Count jobs per category
  final Map<int, int> counts = {};
  for (final j in jobs) {
    counts[j.categoryId] = (counts[j.categoryId] ?? 0) + 1;
  }

  final categories = uniqueNames.entries
      .map((e) => JobCategoryModel(
    id: e.key,
    name: e.value,
    jobsCount: counts[e.key], // if your model supports this
  ))
      .toList()
    ..sort((a, b) => a.name.compareTo(b.name));

  return AsyncValue.data(categories);
});
