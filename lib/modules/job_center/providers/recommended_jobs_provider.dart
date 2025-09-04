import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:work_app/modules/job_center/providers/skills_interests_provider.dart';
import '../models/job_model.dart';
import 'job_provider.dart';

final recommendedJobsProvider = Provider<List<Job>>((ref) {
  final userSkills = ref.watch(skillsInterestsProvider).map((skill) => skill.title).toList();
  final jobs = ref.watch(jobProvider).jobs.values.expand((jobs) => jobs).toList();

  return jobs.where((job) {
    return job.requiredSkills.any((skill) => userSkills.contains(skill));
  }).toList();
});

