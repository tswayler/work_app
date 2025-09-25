// lib/modules/job_center/providers/recently_viewed_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job_model.dart';

class RecentlyViewedJobsNotifier extends StateNotifier<List<Job>> {
  RecentlyViewedJobsNotifier() : super([]);

  void addJob(Job job) {
    // prevent duplicates
    state = [
      job,
      ...state.where((j) => j.id != job.id),
    ].take(10).toList(); // limit to last 10
  }

  void clear() => state = [];
}

final recentlyViewedJobsProvider =
StateNotifierProvider<RecentlyViewedJobsNotifier, List<Job>>(
        (ref) => RecentlyViewedJobsNotifier());
