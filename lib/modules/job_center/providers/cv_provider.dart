// lib/modules/job_center/providers/cv_provider.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cv.dart';

final cvProvider =
StateNotifierProvider<CVNotifier, AsyncValue<List<CV>>>((ref) {
  return CVNotifier();
});

class CVNotifier extends StateNotifier<AsyncValue<List<CV>>> {
  CVNotifier() : super(const AsyncValue.loading()) {
    fetchCVs();
  }

  static const _prefsKey = 'jobcenter_cvs_v1';
  static const _cvFolderName = 'cvs';

  // ---------------------------
  // Public API
  // ---------------------------

  Future<void> fetchCVs() async {
    state = const AsyncValue.loading();
    try {
      final list = await _loadAll();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Copies [file] into app storage and creates a local CV entry.
  Future<void> uploadCV({required String title, required File file}) async {
    try {
      final copied = await _copyIntoAppDir(file);

      final now = DateTime.now();
      final newCv = CV(
        id: now.microsecondsSinceEpoch,       // int
        userId: 0,                            // 🔁 set your real user id if needed
        title: title.trim().isEmpty
            ? _stripPdf(p.basename(file.path))
            : title.trim(),
        fileUrl: copied.path,                 // absolute local path
        fileName: p.basename(copied.path),    // required by your model
        dateUploaded: now,
      );

      final current = [...(state.value ?? <CV>[])];
      current.insert(0, newCv);
      await _persist(current);
      state = AsyncValue.data(current);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteCV(int cvId) async {
    try {
      final current = [...(state.value ?? <CV>[])];
      final idx = current.indexWhere((c) => c.id == cvId);
      if (idx == -1) return;

      // Try deleting the local file
      try {
        final f = File(current[idx].fileUrl);
        if (await f.exists()) {
          await f.delete();
        }
      } catch (_) { /* ignore */ }

      current.removeAt(idx);
      await _persist(current);
      state = AsyncValue.data(current);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Optional: rename a CV (no copyWith on your model, so rebuild the object)
  Future<void> renameCV(int cvId, String newTitle) async {
    final current = [...(state.value ?? <CV>[])];
    final idx = current.indexWhere((c) => c.id == cvId);
    if (idx == -1) return;

    final cv = current[idx];
    final updated = CV(
      id: cv.id,
      userId: cv.userId,
      title: newTitle.trim().isEmpty ? cv.title : newTitle.trim(),
      fileUrl: cv.fileUrl,
      fileName: cv.fileName,
      dateUploaded: cv.dateUploaded,
    );

    current[idx] = updated;
    await _persist(current);
    state = AsyncValue.data(current);
  }

  // ---------------------------
  // Internal helpers
  // ---------------------------

  Future<Directory> _cvDir() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, _cvFolderName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _copyIntoAppDir(File src) async {
    final dir = await _cvDir();
    var name = p.basename(src.path);
    if (!name.toLowerCase().endsWith('.pdf')) {
      name = '$name.pdf';
    }

    var dest = File(p.join(dir.path, name));
    if (await dest.exists()) {
      final base = p.basenameWithoutExtension(name);
      final ext = p.extension(name);
      dest = File(
        p.join(dir.path, '${base}_${DateTime.now().millisecondsSinceEpoch}$ext'),
      );
    }

    return src.copy(dest.path);
  }

  Future<List<CV>> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return <CV>[];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final list = decoded
          .map((m) => _cvFromMap(m as Map<String, dynamic>))
          .whereType<CV>()
          .toList();

      // prune entries with missing files
      final pruned = <CV>[];
      for (final cv in list) {
        if (await File(cv.fileUrl).exists()) {
          pruned.add(cv);
        }
      }
      if (pruned.length != list.length) {
        await _persist(pruned);
      }
      return pruned;
    } catch (e) {
      if (kDebugMode) print('[CV] decode error: $e');
      return <CV>[];
    }
  }

  Future<void> _persist(List<CV> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(list.map(_cvToMap).toList());
    await prefs.setString(_prefsKey, encoded);
  }

  Map<String, dynamic> _cvToMap(CV cv) => {
    'id': cv.id,
    'userId': cv.userId,
    'title': cv.title,
    'fileUrl': cv.fileUrl,
    'fileName': cv.fileName,
    'dateUploaded': cv.dateUploaded.toIso8601String(),
  };

  CV? _cvFromMap(Map<String, dynamic> m) {
    try {
      return CV(
        id: (m['id'] is int)
            ? m['id'] as int
            : int.tryParse('${m['id']}') ??
            DateTime.now().microsecondsSinceEpoch,
        userId: (m['userId'] is int)
            ? m['userId'] as int
            : int.tryParse('${m['userId']}') ?? 0,
        title: (m['title'] as String?) ?? 'CV',
        fileUrl: (m['fileUrl'] as String?) ?? '',
        fileName: (m['fileName'] as String?) ?? 'cv.pdf',
        dateUploaded:
        DateTime.tryParse(m['dateUploaded'] as String? ?? '') ??
            DateTime.now(),
      );
    } catch (e) {
      if (kDebugMode) print('[CV] _cvFromMap error: $e');
      return null;
    }
  }

  String _stripPdf(String name) => p.basenameWithoutExtension(name).isEmpty
      ? 'My CV'
      : p.basenameWithoutExtension(name);
}
