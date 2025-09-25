// lib/modules/job_center/providers/suggested_categories_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:work_app/modules/job_center/providers/skills_interests_provider.dart';
import 'package:work_app/modules/job_center/providers/job_provider.dart';

final suggestedCategoriesProvider = Provider<List<String>>((ref) {
  final userSkills =
  ref.watch(skillsInterestsProvider).map((s) => s.title).toList();
  final jobs = ref.watch(jobProvider).jobs.values.expand((j) => j).toList();

  if (userSkills.isEmpty) return [];

  // Collect categories from jobs that match skills
  final matchingCategories = jobs
      .where((job) =>
      job.requiredSkills.any((skill) => userSkills.contains(skill)))
      .map((job) => job.category)
      .where((category) => category.isNotEmpty)
      .toSet()
      .toList();

  return matchingCategories;
});
