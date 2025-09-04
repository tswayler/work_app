import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecentSearchesState {
  final List<String> queries; // MRU
  final List<int> jobIds;     // MRU

  const RecentSearchesState({
    this.queries = const [],
    this.jobIds = const [],
  });

  RecentSearchesState copyWith({
    List<String>? queries,
    List<int>? jobIds,
  }) =>
      RecentSearchesState(
        queries: queries ?? this.queries,
        jobIds: jobIds ?? this.jobIds,
      );
}

class RecentSearchesController extends StateNotifier<RecentSearchesState> {
  RecentSearchesController() : super(const RecentSearchesState()) {
    _load();
  }

  static const _kQueriesKey = 'wa_recent_queries';
  static const _kJobsKey = 'wa_recent_job_ids';
  static const _kMaxItems = 8;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final qsRaw = prefs.getString(_kQueriesKey);
    final idsRaw = prefs.getString(_kJobsKey);

    final qs = (qsRaw != null)
        ? (jsonDecode(qsRaw) as List).whereType<String>().toList()
        : <String>[];
    final ids = (idsRaw != null)
        ? (jsonDecode(idsRaw) as List)
        .map((e) => e is int ? e : int.tryParse(e.toString()))
        .whereType<int>()
        .toList()
        : <int>[];

    state = state.copyWith(queries: qs, jobIds: ids);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kQueriesKey, jsonEncode(state.queries));
    await prefs.setString(_kJobsKey, jsonEncode(state.jobIds));
  }

  Future<void> addQuery(String raw) async {
    final q = raw.trim();
    if (q.isEmpty) return;

    // de-dupe (case-insensitive)
    final existing = state.queries.where((x) => x.toLowerCase() == q.toLowerCase());
    final list = List<String>.from(state.queries.where((x) => x.toLowerCase() != q.toLowerCase()));
    list.insert(0, q);
    if (list.length > _kMaxItems) list.removeRange(_kMaxItems, list.length);

    state = state.copyWith(queries: list);
    await _save();
  }

  Future<void> addJobId(int id) async {
    final list = List<int>.from(state.jobIds.where((x) => x != id));
    list.insert(0, id);
    if (list.length > _kMaxItems) list.removeRange(_kMaxItems, list.length);

    state = state.copyWith(jobIds: list);
    await _save();
  }

  Future<void> clearQueries() async {
    state = state.copyWith(queries: []);
    await _save();
  }

  Future<void> clearJobs() async {
    state = state.copyWith(jobIds: []);
    await _save();
  }
}

final recentSearchesProvider =
StateNotifierProvider<RecentSearchesController, RecentSearchesState>(
      (ref) => RecentSearchesController(),
);
