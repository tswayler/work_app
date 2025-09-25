// lib/modules/job_center/providers/recently_searched_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final recentlySearchedProvider =
StateNotifierProvider<RecentlySearchedNotifier, List<String>>((ref) {
  return RecentlySearchedNotifier()..loadFromStorage();
});

class RecentlySearchedNotifier extends StateNotifier<List<String>> {
  static const _storageKey = "recently_searched";
  RecentlySearchedNotifier() : super([]);

  /// 🔹 Load from SharedPreferences
  Future<void> loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_storageKey);
    if (stored != null) {
      state = stored;
    }
  }

  /// 🔹 Save to SharedPreferences
  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, state);
  }

  /// 🔹 Add search term
  void addSearchTerm(String term) {
    if (term.trim().isEmpty) return;
    final updated = [...state];
    updated.remove(term); // Remove if it already exists
    updated.insert(0, term); // Insert at the top
    if (updated.length > 8) updated.removeLast(); // Keep max 8
    state = updated;
    _saveToStorage();
  }

  /// 🔹 Clear all
  void clearAll() {
    state = [];
    _saveToStorage();
  }
}
