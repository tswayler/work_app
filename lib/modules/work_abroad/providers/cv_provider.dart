// lib/modules/work_abroad/providers/cv_provider.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cv_model.dart';

const _kCvsPrefsKey = 'wa_cvs';

class CvsNotifier extends StateNotifier<AsyncValue<List<CvModel>>> {
  CvsNotifier() : super(const AsyncValue.loading()) {
    fetchCvs();
  }

  Future<void> fetchCvs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kCvsPrefsKey);
      if (raw == null || raw.isEmpty) {
        state = const AsyncValue.data(<CvModel>[]);
        return;
      }
      final list = (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((m) => CvModel.fromJson(Map<String, dynamic>.from(m)))
          .toList();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> _persist(List<CvModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kCvsPrefsKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  /// Add a CV using a picked file (local only).
  Future<void> addFromFile(File file) async {
    try {
      final current = state.valueOrNull ?? <CvModel>[];
      final cv = CvModel(
        id: DateTime.now().millisecondsSinceEpoch,
        fileName: file.uri.pathSegments.isNotEmpty
            ? file.uri.pathSegments.last
            : 'cv_${DateTime.now().millisecondsSinceEpoch}.pdf',
        filePath: file.path,
        fileUrl: file.path, // use local path as "url"
      );
      final updated = [...current, cv];
      await _persist(updated);
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// Remove a CV by id.
  Future<void> removeById(int id) async {
    try {
      final current = state.valueOrNull ?? <CvModel>[];
      final updated = current.where((c) => c.id != id).toList();
      await _persist(updated);
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// Clear all CVs (optional helper)
  Future<void> clearAll() async {
    try {
      await _persist(<CvModel>[]);
      state = const AsyncValue.data(<CvModel>[]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final cvProvider =
StateNotifierProvider<CvsNotifier, AsyncValue<List<CvModel>>>(
      (ref) => CvsNotifier(),
);
