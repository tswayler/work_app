import 'dart:async'; // ⬅️ Timers for grace window
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/applied_job.dart';
import '../models/user_model.dart';
import '../models/work_abroad_job_model.dart'; // keep: used by applyForJob(..)

/// Storage key per-user
String _keyForUser(int userId) => 'wa_applied_jobs_$userId';

/// Resolve current WA userId from SharedPreferences (`wa_user`)
Future<int?> _currentUserId() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString('wa_user');
  if (raw == null) return null;
  try {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final user = UserModel.fromJson(map);
    return user.id; // nullable in UserModel, so this can be null
  } catch (_) {
    return null;
  }
}

/// Read list for a user
Future<List<AppliedJob>> _loadForUser(int userId) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_keyForUser(userId));
  if (raw == null || raw.isEmpty) return <AppliedJob>[];
  return AppliedJob.listFromJsonString(raw);
}

/// Save list for a user
Future<void> _saveForUser(int userId, List<AppliedJob> items) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_keyForUser(userId), AppliedJob.listToJsonString(items));
}

class AppliedJobsNotifier extends StateNotifier<AsyncValue<List<AppliedJob>>> {
  AppliedJobsNotifier() : super(const AsyncValue.loading()) {
    fetchAppliedJobs();
  }

  /// Keep track of active finalize timers per application id
  final Map<int, Timer> _withdrawTimers = {};

  @override
  void dispose() {
    for (final t in _withdrawTimers.values) {
      t.cancel();
    }
    _withdrawTimers.clear();
    super.dispose();
  }

  /// Load from local storage per current user.
  /// Also: finalize any expired pending withdrawals, and re-schedule timers.
  Future<void> fetchAppliedJobs() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final userId = await _currentUserId();
      if (userId == null) return <AppliedJob>[];

      final items = await _loadForUser(userId);

      final now = DateTime.now();
      final toRemoveIds = <int>[];
      for (final a in items) {
        final until = a.withdrawPendingUntil;
        if (until != null) {
          if (until.isBefore(now)) {
            // already expired -> remove now
            toRemoveIds.add(a.id);
          } else {
            // still pending -> (re)schedule finalization
            _scheduleFinalizeTimer(userId, a.id, until);
          }
        }
      }

      if (toRemoveIds.isNotEmpty) {
        final updated = items.where((a) => !toRemoveIds.contains(a.id)).toList();
        await _saveForUser(userId, updated);
        return updated;
      }

      return items;
    });
  }

  /// Convenience: check if a job is already applied (uses in-memory state if available)
  Future<bool> hasApplied(int jobId) async {
    final userId = await _currentUserId();
    if (userId == null) return false;
    final current = state.value ?? await _loadForUser(userId);
    return current.any((a) => a.jobId == jobId);
  }

  /// Apply using a full model (kept for existing callers)
  Future<void> applyForJob(WorkAbroadJobModel job) async {
    final userId = await _currentUserId();
    if (userId == null) return;

    final current = state.value ?? await _loadForUser(userId);

    if (current.any((a) => a.jobId == job.id)) return;

    final nextId = current.isEmpty
        ? 1
        : current.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;

    final newItem = AppliedJob(
      id: nextId,
      userId: userId,
      jobId: job.id,
      jobTitle: job.title,
      companyName: job.companyName,
      location: job.country ?? '',
      appliedAt: DateTime.now(),
      status: 'pending',
    );

    final updated = [...current, newItem];
    await _saveForUser(userId, updated);
    state = AsyncValue.data(updated);
  }

  /// Apply when you only have id + basic strings (ideal for your dialog)
  Future<void> applyForJobById({
    required int jobId,
    required String jobTitle,
    required String companyName,
    required String location,
  }) async {
    final userId = await _currentUserId();
    if (userId == null) return;

    final current = state.value ?? await _loadForUser(userId);

    if (current.any((a) => a.jobId == jobId)) return;

    final nextId = current.isEmpty
        ? 1
        : current.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;

    final newItem = AppliedJob(
      id: nextId,
      userId: userId,
      jobId: jobId,
      jobTitle: jobTitle,
      companyName: companyName,
      location: location,
      appliedAt: DateTime.now(),
      status: 'pending',
    );

    final updated = [...current, newItem];
    await _saveForUser(userId, updated);
    state = AsyncValue.data(updated);
  }

  /// Start a grace window: mark as pending withdrawal, save, and schedule finalization.
  Future<void> requestWithdrawalWithGracePeriod(
      int applicationId, {
        Duration grace = const Duration(minutes: 2),
      }) async {
    final userId = await _currentUserId();
    if (userId == null) return;

    final current = state.value ?? await _loadForUser(userId);
    final idx = current.indexWhere((a) => a.id == applicationId);
    if (idx == -1) return;

    final until = DateTime.now().add(grace);

    // Update the item with withdrawPendingUntil (and optional status tweak if you want)
    final updatedItem = current[idx].copyWith(
      withdrawPendingUntil: until,
      // status: 'under review', // optionally adjust the label
    );

    final updated = [...current]..[idx] = updatedItem;

    await _saveForUser(userId, updated);
    state = AsyncValue.data(updated);

    _scheduleFinalizeTimer(userId, applicationId, until);
  }

  /// Optional: allow user to undo within the grace window
  Future<void> undoPendingWithdrawal(int applicationId) async {
    final userId = await _currentUserId();
    if (userId == null) return;

    final current = state.value ?? await _loadForUser(userId);
    final idx = current.indexWhere((a) => a.id == applicationId);
    if (idx == -1) return;

    // Cancel any scheduled timer
    _withdrawTimers[applicationId]?.cancel();
    _withdrawTimers.remove(applicationId);

    final updatedItem = current[idx].copyWith(
      withdrawPendingUntil: null,
    );

    final updated = [...current]..[idx] = updatedItem;

    await _saveForUser(userId, updated);
    state = AsyncValue.data(updated);
  }

  /// Internal: schedule final removal when grace expires
  void _scheduleFinalizeTimer(int userId, int applicationId, DateTime until) {
    // Cancel existing timer for this id (if any)
    _withdrawTimers[applicationId]?.cancel();

    final remaining = until.difference(DateTime.now());
    if (remaining.isNegative) {
      // If already past, finalize immediately
      _finalizeWithdrawal(userId, applicationId);
      return;
    }

    _withdrawTimers[applicationId] = Timer(remaining, () async {
      await _finalizeWithdrawal(userId, applicationId);
    });
  }

  /// Internal: finalize (remove) an application
  Future<void> _finalizeWithdrawal(int userId, int applicationId) async {
    // Guard against double-calls
    _withdrawTimers[applicationId]?.cancel();
    _withdrawTimers.remove(applicationId);

    final current = state.value ?? await _loadForUser(userId);
    final updated = current.where((a) => a.id != applicationId).toList();

    await _saveForUser(userId, updated);
    state = AsyncValue.data(updated);
  }

  /// Immediate cancel (kept for tooling/tests or if you want a “Withdraw now” option)
  Future<void> cancelApplication(int applicationId) async {
    final userId = await _currentUserId();
    if (userId == null) return;

    // Also cancel any pending timer
    _withdrawTimers[applicationId]?.cancel();
    _withdrawTimers.remove(applicationId);

    final current = state.value ?? await _loadForUser(userId);
    final updated = current.where((a) => a.id != applicationId).toList();
    await _saveForUser(userId, updated);
    state = AsyncValue.data(updated);
  }

  /// Clear all for current user
  Future<void> clearAll() async {
    final userId = await _currentUserId();
    if (userId == null) return;

    // Cancel all timers
    for (final t in _withdrawTimers.values) {
      t.cancel();
    }
    _withdrawTimers.clear();

    await _saveForUser(userId, <AppliedJob>[]);
    state = const AsyncValue.data(<AppliedJob>[]);
  }
}

/// Riverpod provider
final appliedJobsProvider =
StateNotifierProvider<AppliedJobsNotifier, AsyncValue<List<AppliedJob>>>(
      (ref) => AppliedJobsNotifier(),
);
