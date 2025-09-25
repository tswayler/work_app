import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart'; // ✅ for unique IDs
import '../models/applied_job.dart';
import '../models/user_model.dart';
import '../models/work_abroad_job_model.dart';
import '../models/work_abroad_notifications.dart';
import 'work_abroad_notifications_provider.dart'; // ✅ provider

/// Storage key per-user
String _keyForUser(int userId) => 'wa_applied_jobs_$userId';

Future<int?> _currentUserId() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString('wa_user');
  if (raw == null) return null;
  try {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final user = UserModel.fromJson(map);
    return user.id;
  } catch (_) {
    return null;
  }
}

Future<List<AppliedJob>> _loadForUser(int userId) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_keyForUser(userId));
  if (raw == null || raw.isEmpty) return <AppliedJob>[];
  return AppliedJob.listFromJsonString(raw);
}

Future<void> _saveForUser(int userId, List<AppliedJob> items) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_keyForUser(userId), AppliedJob.listToJsonString(items));
}

class AppliedJobsNotifier extends StateNotifier<AsyncValue<List<AppliedJob>>> {
  final Ref ref;

  AppliedJobsNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetchAppliedJobs();
  }

  final Map<int, Timer> _withdrawTimers = {};

  @override
  void dispose() {
    for (final t in _withdrawTimers.values) {
      t.cancel();
    }
    _withdrawTimers.clear();
    super.dispose();
  }

  Future<void> fetchAppliedJobs() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final userId = await _currentUserId();
      if (userId == null) return <AppliedJob>[];

      final items = await _loadForUser(userId);

      final now = DateTime.now();
      final toRemove = <AppliedJob>[];
      for (final a in items) {
        final until = a.withdrawPendingUntil;
        if (until != null) {
          if (until.isBefore(now)) {
            toRemove.add(a);
          } else {
            _scheduleFinalizeTimer(userId, a.id, until);
          }
        }
      }

      if (toRemove.isNotEmpty) {
        for (final a in toRemove) {
          final notification = WorkAbroadNotification(
            title: "Application Withdrawn",
            body:
            "Your application for ${a.jobTitle} at ${a.companyName} has been withdrawn.",
            type: WorkAbroadNotificationType.jobApplication,
            metadata: {
              "jobId": a.jobId.toString(),
            },
          );
          ref.read(workAbroadNotificationsProvider.notifier).addNotification(notification);
        }
        final updated = items
            .where((a) => !toRemove.map((x) => x.id).contains(a.id))
            .toList();
        await _saveForUser(userId, updated);
        return updated;
      }

      return items;
    });
  }

  Future<bool> hasApplied(int jobId) async {
    final userId = await _currentUserId();
    if (userId == null) return false;
    final current = state.value ?? await _loadForUser(userId);
    return current.any((a) => a.jobId == jobId);
  }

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

    // ✅ Notification
    final notification = WorkAbroadNotification(
      title: "Application Submitted",
      body: "You applied for ${job.title} at ${job.companyName}.",
      type: WorkAbroadNotificationType.jobApplication,
      metadata: {
        "jobId": job.id.toString(),
      },
    );
    ref.read(workAbroadNotificationsProvider.notifier).addNotification(notification);
  }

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

    // ✅ Notification
    final notification = WorkAbroadNotification(
      title: "Application Submitted",
      body: "You applied for $jobTitle at $companyName.",
      type: WorkAbroadNotificationType.jobApplication,
      metadata: {
        "jobId": jobId.toString(),
      },
    );
    ref.read(workAbroadNotificationsProvider.notifier).addNotification(notification);
  }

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
    final updatedItem = current[idx].copyWith(withdrawPendingUntil: until);
    final updated = [...current]..[idx] = updatedItem;

    await _saveForUser(userId, updated);
    state = AsyncValue.data(updated);

    final notification = WorkAbroadNotification(
      title: "Withdrawal Requested",
      body:
      "Your application for ${updatedItem.jobTitle} at ${updatedItem.companyName} will be withdrawn in "
          "${grace.inMinutes > 0 ? '${grace.inMinutes} minute${grace.inMinutes == 1 ? '' : 's'}' : '${grace.inSeconds}s'} unless you undo.",
      type: WorkAbroadNotificationType.jobApplication,
      metadata: {
        "jobId": updatedItem.jobId.toString(),
      },
    );
    ref.read(workAbroadNotificationsProvider.notifier).addNotification(notification);

    _scheduleFinalizeTimer(userId, applicationId, until);
  }

  Future<void> undoPendingWithdrawal(int applicationId) async {
    final userId = await _currentUserId();
    if (userId == null) return;

    final current = state.value ?? await _loadForUser(userId);
    final idx = current.indexWhere((a) => a.id == applicationId);
    if (idx == -1) return;

    _withdrawTimers[applicationId]?.cancel();
    _withdrawTimers.remove(applicationId);

    final original = current[idx];
    final updatedItem = original.copyWith(withdrawPendingUntil: null);
    final updated = [...current]..[idx] = updatedItem;

    await _saveForUser(userId, updated);
    state = AsyncValue.data(updated);

    final notification = WorkAbroadNotification(
      title: "Withdrawal Cancelled",
      body: "Your application for ${original.jobTitle} at ${original.companyName} remains active.",
      type: WorkAbroadNotificationType.jobApplication,
      metadata: {
        "jobId": original.jobId.toString(),
      },
    );
    ref.read(workAbroadNotificationsProvider.notifier).addNotification(notification);
  }

  void _scheduleFinalizeTimer(int userId, int applicationId, DateTime until) {
    _withdrawTimers[applicationId]?.cancel();

    final remaining = until.difference(DateTime.now());
    if (remaining.isNegative) {
      _finalizeWithdrawal(userId, applicationId);
      return;
    }

    _withdrawTimers[applicationId] = Timer(remaining, () async {
      await _finalizeWithdrawal(userId, applicationId);
    });
  }

  Future<void> _finalizeWithdrawal(int userId, int applicationId) async {
    _withdrawTimers[applicationId]?.cancel();
    _withdrawTimers.remove(applicationId);

    final current = state.value ?? await _loadForUser(userId);
    final toRemove = current.firstWhere(
          (a) => a.id == applicationId,
      orElse: () => current.isEmpty
          ? AppliedJob(
        id: applicationId,
        userId: userId,
        jobId: -1,
        jobTitle: 'Unknown Job',
        companyName: 'Unknown Company',
        location: '',
        appliedAt: DateTime.now(),
        status: 'pending',
      )
          : current.first,
    );

    final updated = current.where((a) => a.id != applicationId).toList();
    await _saveForUser(userId, updated);
    state = AsyncValue.data(updated);

    final notification = WorkAbroadNotification(
      title: "Application Withdrawn",
      body: "Your application for ${toRemove.jobTitle} at ${toRemove.companyName} has been withdrawn.",
      type: WorkAbroadNotificationType.jobApplication,
      metadata: {
        "jobId": toRemove.jobId.toString(),
      },
    );
    ref.read(workAbroadNotificationsProvider.notifier).addNotification(notification);
  }

  Future<void> cancelApplication(int applicationId) async {
    final userId = await _currentUserId();
    if (userId == null) return;

    _withdrawTimers[applicationId]?.cancel();
    _withdrawTimers.remove(applicationId);

    final current = state.value ?? await _loadForUser(userId);
    final toRemove = current.firstWhere(
          (a) => a.id == applicationId,
      orElse: () => current.isEmpty
          ? AppliedJob(
        id: applicationId,
        userId: userId,
        jobId: -1,
        jobTitle: 'Unknown Job',
        companyName: 'Unknown Company',
        location: '',
        appliedAt: DateTime.now(),
        status: 'pending',
      )
          : current.first,
    );

    final updated = current.where((a) => a.id != applicationId).toList();
    await _saveForUser(userId, updated);
    state = AsyncValue.data(updated);

    final notification = WorkAbroadNotification(
      title: "Application Withdrawn",
      body: "Your application for ${toRemove.jobTitle} at ${toRemove.companyName} has been withdrawn.",
      type: WorkAbroadNotificationType.jobApplication,
      metadata: {
        "jobId": toRemove.jobId.toString(),
      },
    );
    ref.read(workAbroadNotificationsProvider.notifier).addNotification(notification);
  }

  Future<void> clearAll() async {
    final userId = await _currentUserId();
    if (userId == null) return;

    for (final t in _withdrawTimers.values) {
      t.cancel();
    }
    _withdrawTimers.clear();

    await _saveForUser(userId, <AppliedJob>[]);
    state = const AsyncValue.data(<AppliedJob>[]);
  }
}

final appliedJobsProvider =
StateNotifierProvider<AppliedJobsNotifier, AsyncValue<List<AppliedJob>>>(
      (ref) => AppliedJobsNotifier(ref),
);
