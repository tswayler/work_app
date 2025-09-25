// lib/modules/work_abroad/providers/work_abroad_filter_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkAbroadFilterState {
  final List<String> categories;
  final String? country;
  final String? continent;
  final String? dateRange;

  WorkAbroadFilterState({
    this.categories = const [],
    this.country,
    this.continent,
    this.dateRange,
  });

  WorkAbroadFilterState copyWith({
    List<String>? categories,
    String? country,
    String? continent,
    String? dateRange,
  }) {
    return WorkAbroadFilterState(
      categories: categories ?? this.categories,
      country: country ?? this.country,
      continent: continent ?? this.continent,
      dateRange: dateRange ?? this.dateRange,
    );
  }

  static WorkAbroadFilterState empty() => WorkAbroadFilterState();
}

class WorkAbroadFilterNotifier extends StateNotifier<WorkAbroadFilterState> {
  WorkAbroadFilterNotifier() : super(WorkAbroadFilterState.empty());

  void toggleCategory(String cat) {
    final newCats = [...state.categories];
    if (newCats.contains(cat)) {
      newCats.remove(cat);
    } else {
      newCats.add(cat);
    }
    state = state.copyWith(categories: newCats);
  }

  void setCountry(String? country) =>
      state = state.copyWith(country: country);

  void setContinent(String? continent) =>
      state = state.copyWith(continent: continent);

  void setDateRange(String? range) =>
      state = state.copyWith(dateRange: range);

  void reset() => state = WorkAbroadFilterState.empty();
}

final workAbroadFilterProvider =
StateNotifierProvider<WorkAbroadFilterNotifier, WorkAbroadFilterState>(
        (ref) => WorkAbroadFilterNotifier());
