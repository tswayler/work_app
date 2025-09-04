import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

final jobCategoriesProvider = StateNotifierProvider<JobCategoryNotifier, List<Map<String, dynamic>>>((ref) {
  return JobCategoryNotifier();
});

class JobCategoryNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  JobCategoryNotifier() : super([
    {"name": "IT", "icon": LucideIcons.monitor},
    {"name": "Engineering", "icon": LucideIcons.settings},
    {"name": "Finance", "icon": LucideIcons.dollarSign},
    {"name": "Healthcare", "icon": LucideIcons.heartPulse},
    {"name": "Marketing", "icon": LucideIcons.megaphone},
  ]);

  void filterCategories(String query) {
    state = state
        .where((category) =>
        category['name'].toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
