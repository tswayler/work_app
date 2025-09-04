import 'dart:async';  // Import for debounce functionality
import 'package:flutter_riverpod/flutter_riverpod.dart';

final recentlySearchedProvider = StateNotifierProvider<RecentlySearchedNotifier, List<String>>((ref) {
  return RecentlySearchedNotifier();
});

class RecentlySearchedNotifier extends StateNotifier<List<String>> {
  RecentlySearchedNotifier() : super([]);

  // Debounce logic
  Timer? _debounce;

  // Add search term to recent searches with debounce
  void addSearchTerm(String searchTerm) {
    // If a previous debounce is active, cancel it
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    // Set a new debounce timer to wait for user input to stop
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (searchTerm.isNotEmpty && !state.contains(searchTerm)) {
        // Add the search term at the beginning
        state = [searchTerm, ...state].take(8).toList(); // Ensure maximum of 8 recent searches
      }
    });
  }

  // Clear all recent search terms
  void clearRecentSearches() {
    state = [];
  }
}
