import 'package:flutter_riverpod/flutter_riverpod.dart';

class FilterNotifier extends StateNotifier<Map<String, dynamic>> {
  FilterNotifier() : super({});

  void setFilter(String key, dynamic value) {
    state = {
      ...state,
      key: value,
    };
  }

  void removeFilter(String key) {
    final newState = {...state}..remove(key);
    state = newState;
  }

  void clearFilters() {
    state = {};
  }
}

final filterProvider = StateNotifierProvider<FilterNotifier, Map<String, dynamic>>(
      (ref) => FilterNotifier(),
);
