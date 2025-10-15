// lib/modules/work_abroad/providers/work_abroad_applications_provider.dart

import 'dart:convert';
import 'dart:developer' as dev; // logging to DevTools
import 'package:flutter/foundation.dart'; // debugPrintThrottled
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../models/eligibility_exception.dart';
import '../services/work_abroad_endpoints.dart';
import '../models/applied_job.dart';

/// Public provider to read application state in the UI.
final workAbroadApplicationsProvider =
StateNotifierProvider<WorkAbroadApplicationsNotifier, AsyncValue<List<AppliedJob>>>(
      (ref) => WorkAbroadApplicationsNotifier(ref),
);

/// Convenience selector: returns [] when loading/error.
final myApplicationsProvider = Provider<List<AppliedJob>>(
      (ref) => ref.watch(workAbroadApplicationsProvider).asData?.value ?? const [],
);

/// Convenience selector: quick bool check without hitting network.
final hasAppliedProvider = Provider.family<bool, int>((ref, jobId) {
  final apps = ref.watch(myApplicationsProvider);
  return apps.any((a) => a.jobId == jobId);
});

class WorkAbroadApplicationsNotifier extends StateNotifier<AsyncValue<List<AppliedJob>>> {
  final Ref ref;

  WorkAbroadApplicationsNotifier(this.ref) : super(const AsyncValue.loading()) {
    _loadFromCacheThenRefresh();
  }

  // ───────────────────────────────────────────────────────────
  // Storage keys & helpers
  // ───────────────────────────────────────────────────────────
  static const _prefsKeyAppsPrefix = 'wa_my_applications_'; // + userId

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    // Your auth writes 'auth_token'; keep fallback 'wa_auth_token' just in case.
    return prefs.getString('auth_token') ?? prefs.getString('wa_auth_token');
  }

  /// Robustly retrieve the userId:
  /// 1) direct int key (preferred), 2) parse from stored wa_user JSON.
  Future<int?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();

    final direct = prefs.getInt('wa_user_id') ?? prefs.getInt('user_id');
    if (direct != null && direct > 0) return direct;

    final raw = prefs.getString('wa_user');
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is Map) {
        final v = map['id'];
        if (v is int) return v;
        return int.tryParse('$v');
      }
    } catch (_) {}
    return null;
  }

  String _prefsKeyFor(int userId) => '$_prefsKeyAppsPrefix$userId';

  Future<void> _writeCache(int userId, List<AppliedJob> items) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = AppliedJob.listToJsonString(items);
    await prefs.setString(_prefsKeyFor(userId), raw);
  }

  Future<List<AppliedJob>?> _readCached(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKeyFor(userId));
    if (raw == null || raw.isEmpty) return null;
    return AppliedJob.listFromJsonString(raw);
  }

  Map<String, String> _authJsonHeaders(String token) => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<void> _loadFromCacheThenRefresh() async {
    try {
      final userId = await _getUserId();
      if (userId != null) {
        final cached = await _readCached(userId);
        if (cached != null) {
          state = AsyncValue.data(cached);
        }
      }
    } finally {
      await fetchMyApplications();
    }
  }

  // ───────────────────────────────────────────────────────────
  // Logging helpers
  // ───────────────────────────────────────────────────────────

  String _maskToken(String? token) {
    if (token == null || token.isEmpty) return '';
    final t = token.startsWith('Bearer ') ? token.substring(7) : token;
    if (t.length <= 8) return '***';
    return '${t.substring(0, 4)}***${t.substring(t.length - 4)}';
  }

  String _extractMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final msg = decoded['message']?.toString();
        if (msg != null && msg.isNotEmpty) return msg;

        final errors = decoded['errors'];
        if (errors is Map) {
          final entry = errors.entries.first;
          final val = entry.value;
          String firstMsg;
          if (val is List && val.isNotEmpty) {
            firstMsg = val.first.toString();
          } else {
            firstMsg = val.toString();
          }
          return '${entry.key}: $firstMsg';
        }
      }
    } catch (_) {}
    return body; // raw (non-JSON)
  }

  void _logHttp({
    required String ctx,
    required String method,
    required Uri url,
    Map<String, String>? headers,
    Object? requestBody,
    required http.Response response,
  }) {
    final hdrs = Map<String, String>.from(headers ?? {});
    if (hdrs.containsKey('Authorization')) {
      hdrs['Authorization'] = 'Bearer ${_maskToken(hdrs['Authorization'])}';
    }

    final req = '''
[$ctx] HTTP $method $url
Headers: $hdrs
Request Body: ${requestBody is String ? requestBody : (requestBody == null ? '(none)' : jsonEncode(requestBody))}
''';

    final res = '''
[$ctx] ← ${response.statusCode} ${response.reasonPhrase}
Body: ${response.body}
''';

    dev.log(req, name: 'WorkAbroad.HTTP');
    dev.log(res, name: 'WorkAbroad.HTTP');
    debugPrintThrottled(req);
    debugPrintThrottled(res);
  }

  // ───────────────────────────────────────────────────────────
  // Network API
  // ───────────────────────────────────────────────────────────

  /// GET /api/applications/my-applications
  Future<void> fetchMyApplications() async {
    final token = await _getToken();
    final userId = await _getUserId();

    if (token == null || userId == null) {
      state = const AsyncValue.error(
        'Not authenticated: missing token or userId',
        StackTrace.empty,
      );
      return;
    }

    try {
      final previous = state.asData?.value ?? <AppliedJob>[];
      if (previous.isNotEmpty) {
        state = AsyncValue.data(previous);
      } else {
        state = const AsyncValue.loading();
      }

      final uri = WorkAbroadEndpoints.myApplicationsUri();
      final headers = _authJsonHeaders(token);

      final res = await http.get(uri, headers: headers);

      _logHttp(
        ctx: 'fetchMyApplications',
        method: 'GET',
        url: uri,
        headers: headers,
        requestBody: null,
        response: res,
      );

      if (res.statusCode == 200) {
        final items = _parseApplicationsList(res.body);
        await _writeCache(userId, items);
        state = AsyncValue.data(items);
      } else if (res.statusCode == 401) {
        state = const AsyncValue.error('Unauthorized (401)', StackTrace.empty);
      } else {
        final msg = _extractMessage(res.body);
        state = AsyncValue.error(
          'Failed: ${res.statusCode} ${res.reasonPhrase} — $msg',
          StackTrace.current,
        );
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// POST /api/applications/apply { "job_id": <int> }
  ///
  /// Returns the created/updated application (if API responds with the record),
  /// merges it into state + cache. If API returns only a message, we refresh the list.
  Future<AppliedJob?> applyToJob({required int jobId}) async {
    final token = await _getToken();
    final userId = await _getUserId();

    if (token == null || userId == null) {
      throw StateError('Not authenticated: missing token or userId');
    }

    final payload = {'job_id': jobId};

    final res = await http.post(
      WorkAbroadEndpoints.applyToJobUri(),
      headers: _authJsonHeaders(token),
      body: jsonEncode(payload),
    );

    // Success
    if (res.statusCode == 200 || res.statusCode == 201) {
      final parsed = _tryParseSingleApplication(res.body);
      if (parsed != null) {
        final current = [...(state.asData?.value ?? const <AppliedJob>[])];
        final idx = current.indexWhere((a) => a.id == parsed.id);
        if (idx >= 0) {
          current[idx] = parsed;
        } else {
          current.insert(0, parsed);
        }
        await _writeCache(userId, current);
        state = AsyncValue.data(current);
        return parsed;
      }
      await fetchMyApplications();
      return null;
    }

    // Try to decode JSON once for all error branches
    Map<String, dynamic> _decode(String s) {
      try {
        final d = jsonDecode(s);
        return d is Map ? Map<String, dynamic>.from(d) : <String, dynamic>{};
      } catch (_) {
        return <String, dynamic>{};
      }
    }

    final map = _decode(res.body);
    final message = (map['message'] ?? '${res.statusCode} ${res.reasonPhrase}').toString();
    final bullets = <String>[];

    // Backend’s eligibility list (your sample)
    final errs = map['eligibility_errors'];
    if (errs is List) {
      for (final e in errs) {
        if (e == null) continue;
        bullets.add(e.toString());
      }
    }

    // Laravel validation shape { errors: { field: [msg] } }
    final v = map['errors'];
    if (v is Map && bullets.isEmpty) {
      for (final entry in v.entries) {
        final val = entry.value;
        if (val is List && val.isNotEmpty) {
          bullets.add('${entry.key}: ${val.first}');
        } else if (val != null) {
          bullets.add('${entry.key}: $val');
        }
      }
    }

    if (res.statusCode == 400 || res.statusCode == 422) {
      throw EligibilityException(
        title: res.statusCode == 422 ? 'Validation failed' : 'Not eligible',
        message: message,
        bullets: bullets,
      );
    }
    if (res.statusCode == 401) {
      throw StateError('Unauthorized (401)');
    }

    throw StateError('Apply failed: ${res.statusCode} ${res.reasonPhrase}');
  }

  // ───────────────────────────────────────────────────────────
  // Helpers used by your dialog/UI
  // ───────────────────────────────────────────────────────────

  /// Returns true if an application exists for [jobId].
  /// If [refresh] is true (or we have no data yet), it will fetch from API first.
  Future<bool> hasApplied(int jobId, {bool refresh = false}) async {
    var list = state.asData?.value ?? const <AppliedJob>[];
    if (refresh || list.isEmpty) {
      await fetchMyApplications();
      list = state.asData?.value ?? const <AppliedJob>[];
    }
    return list.any((a) => a.jobId == jobId);
  }

  /// Convenience wrapper around [applyToJob] that can also hydrate UI fields
  /// (jobTitle/companyName/location) in the locally-cached record used by the UI.
  Future<AppliedJob?> applyForJobById({
    required int jobId,
    String? jobTitle,
    String? companyName,
    String? location,
  }) async {
    final created = await applyToJob(jobId: jobId);
    if (created == null) return null;

    final shouldHydrate =
        (jobTitle != null) || (companyName != null) || (location != null);
    if (!shouldHydrate) return created;

    final userId = await _getUserId();
    final current = [...(state.asData?.value ?? const <AppliedJob>[])];
    final i = current.indexWhere((a) => a.id == created.id);
    final hydrated = created.copyWith(
      jobTitle: jobTitle ?? created.jobTitle,
      companyName: companyName ?? created.companyName,
      location: location ?? created.location,
    );

    if (i >= 0) {
      current[i] = hydrated;
    } else {
      current.insert(0, hydrated);
    }

    if (userId != null) {
      await _writeCache(userId, current);
    }
    state = AsyncValue.data(current);
    return hydrated;
  }

  /// Manual refresh (e.g., pull-to-refresh in UI)
  Future<void> refresh() => fetchMyApplications();

  // ───────────────────────────────────────────────────────────
  // JSON parsing helpers
  // ───────────────────────────────────────────────────────────

  List<AppliedJob> _parseApplicationsList(String body) {
    try {
      final decoded = jsonDecode(body);

      // { data: [...] }
      if (decoded is Map && decoded['data'] is List) {
        return (decoded['data'] as List)
            .whereType<Map>()
            .map((m) => AppliedJob.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }

      // Bare list
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((m) => AppliedJob.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }
    } catch (_) {}
    return const <AppliedJob>[];
  }

  AppliedJob? _tryParseSingleApplication(String body) {
    try {
      final decoded = jsonDecode(body);

      // { data: { ... } }
      if (decoded is Map && decoded['data'] is Map) {
        return AppliedJob.fromJson(Map<String, dynamic>.from(decoded['data']));
      }

      // Single object
      if (decoded is Map) {
        if (decoded.containsKey('id') || decoded.containsKey('job_id')) {
          return AppliedJob.fromJson(Map<String, dynamic>.from(decoded));
        }
      }
    } catch (_) {}
    return null;
  }
}
