import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/job_model.dart';

final savedJobsProvider = StateNotifierProvider<SavedJobsNotifier, List<Job>>(
      (ref) => SavedJobsNotifier(),
);

class SavedJobsNotifier extends StateNotifier<List<Job>> {
  static const _prefsKey = 'saved_jobs';

  SavedJobsNotifier() : super([]) {
    _loadSavedJobs();
  }

  Future<void> _loadSavedJobs() async {
    final prefs = await SharedPreferences.getInstance();
    final jobJsonList = prefs.getStringList(_prefsKey) ?? [];

    state = jobJsonList
        .map((jsonStr) => Job.fromMap(json.decode(jsonStr)))
        .toList();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final jobJsonList = state.map((job) => json.encode(job.toMap())).toList();
    await prefs.setStringList(_prefsKey, jobJsonList);
  }

  void toggleJob(Job job) {
    final exists = state.any((j) => j.id == job.id);
    if (exists) {
      state = state.where((j) => j.id != job.id).toList();
    } else {
      state = [...state, job];
    }
    _saveToPrefs(); // persist after every toggle
  }
}
