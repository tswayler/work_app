import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/skills_interest.dart';

class SkillsInterestsNotifier extends StateNotifier<List<SkillInterest>> {
  SkillsInterestsNotifier() : super([]);

  void addSkillInterest(SkillInterest skill) {
    if (state.any((s) => s.title == skill.title)) return; // Prevent duplicates
    state = [...state, skill];
  }

  void removeSkillInterest(String skillTitle) {
    state = state.where((skill) => skill.title != skillTitle).toList();
  }

  void toggleSkillInterest(SkillInterest skill) {
    if (state.any((s) => s.title == skill.title)) {
      removeSkillInterest(skill.title);
    } else {
      addSkillInterest(skill);
    }
  }
}

final skillsInterestsProvider =
StateNotifierProvider<SkillsInterestsNotifier, List<SkillInterest>>((ref) {
  return SkillsInterestsNotifier();
});
