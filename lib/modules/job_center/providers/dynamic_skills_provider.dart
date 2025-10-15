import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/skills_interest.dart';
import 'job_provider.dart';

final dynamicSkillsProvider = Provider<Map<String, List<SkillInterest>>>((ref) {
  final jobsMap = ref.watch(jobProvider).jobs;

  final Map<String, List<SkillInterest>> skillsByCategory = {};

  for (final entry in jobsMap.entries) {
    final category = entry.key;
    final skills = entry.value.expand((job) => job.requiredSkills).toSet();

    skillsByCategory[category] = skills
        .map(
          (s) => SkillInterest(
        title: s,
        icon: CupertinoIcons.star, // outline = default unselected
        isPredefined: true,
      ),
    )
        .toList();
  }

  return skillsByCategory;
});
