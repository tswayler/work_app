import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/skills_interest.dart';

class SkillsInterestsNotifier extends StateNotifier<List<SkillInterest>> {
  SkillsInterestsNotifier() : super([]);

  void addSkillInterest(SkillInterest skill) {
    if (state.any((s) => s.title.toLowerCase() == skill.title.toLowerCase())) return;
    state = [...state, skill];
  }

  void removeSkillInterest(String skillTitle) {
    state = state
        .where((skill) => skill.title.toLowerCase() != skillTitle.toLowerCase())
        .toList();
  }

  void toggleSkillInterest(SkillInterest skill) {
    final exists = state.any((s) => s.title.toLowerCase() == skill.title.toLowerCase());
    if (exists) {
      removeSkillInterest(skill.title);
    } else {
      addSkillInterest(skill);
    }
  }
}

final skillsInterestsProvider =
StateNotifierProvider<SkillsInterestsNotifier, List<SkillInterest>>((ref) {
  return SkillsInterestsNotifier(); // ✅ starts empty
});
