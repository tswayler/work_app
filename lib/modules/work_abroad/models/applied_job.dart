// lib/modules/work_abroad/models/applied_job.dart
import 'dart:convert';
import 'jobs/work_abroad_job_model.dart';

/// Domain model for records in the `job_applications` table.
///
/// Core persisted columns mirror the table exactly:
/// - id, user_id, job_id, status
/// - shortlisted_at, approved_at, promoted_at
/// - shortlisted_by, approved_by, promoted_by
/// - created_at, updated_at
///
/// UI-only convenience fields remain optional and are NOT serialized to API:
/// - jobTitle, companyName, location, withdrawPendingUntil, job
///
/// When caching locally (e.g., SharedPreferences), we DO include the UI-only
/// fields so your app can render quickly offline. If you prefer not to persist
/// those locally, just remove them from `toJson()`.
class AppliedJob {
  // ====== CORE PERSISTED FIELDS (mirror `job_applications`) ======
  final int id;
  final int userId;
  final int jobId;

  /// Raw status string as stored in DB (e.g., "pending", "shortlisted", etc.)
  final String status;

  final DateTime? shortlistedAt;
  final DateTime? approvedAt;
  final DateTime? promotedAt;

  final int? shortlistedBy;
  final int? approvedBy;
  final int? promotedBy;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  // ====== UI / RUNTIME-ONLY FIELDS (not part of DB table) ======
  /// Convenience labels (populated by your provider after joining with jobs).
  final String? jobTitle;
  final String? companyName;
  final String? location;

  /// ⏳ When set, this application is in a grace window and should look disabled/greyed.
  /// After this time passes, the provider will finalize the withdrawal and remove the item.
  final DateTime? withdrawPendingUntil;

  /// NOTE: Runtime/UI convenience only. NOT serialized to API.
  final WorkAbroadJobModel? job;

  const AppliedJob({
    // core
    required this.id,
    required this.userId,
    required this.jobId,
    required this.status,
    this.shortlistedAt,
    this.approvedAt,
    this.promotedAt,
    this.shortlistedBy,
    this.approvedBy,
    this.promotedBy,
    this.createdAt,
    this.updatedAt,
    // ui-only
    this.jobTitle,
    this.companyName,
    this.location,
    this.withdrawPendingUntil,
    this.job,
  });

  // ---------- Derived helpers ----------

  /// True when the grace window is active.
  bool get isWithdrawalPending =>
      withdrawPendingUntil != null &&
          withdrawPendingUntil!.isAfter(DateTime.now());

  /// Optional typed status helper for cleaner UI logic.
  JobApplicationStatus get statusEnum =>
      JobApplicationStatusX.parse(status);

  // ---------- Copy ----------

  AppliedJob copyWith({
    int? id,
    int? userId,
    int? jobId,
    String? status,
    DateTime? shortlistedAt,
    DateTime? approvedAt,
    DateTime? promotedAt,
    int? shortlistedBy,
    int? approvedBy,
    int? promotedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? jobTitle,
    String? companyName,
    String? location,
    DateTime? withdrawPendingUntil,
    WorkAbroadJobModel? job,
  }) {
    return AppliedJob(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      jobId: jobId ?? this.jobId,
      status: status ?? this.status,
      shortlistedAt: shortlistedAt ?? this.shortlistedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      promotedAt: promotedAt ?? this.promotedAt,
      shortlistedBy: shortlistedBy ?? this.shortlistedBy,
      approvedBy: approvedBy ?? this.approvedBy,
      promotedBy: promotedBy ?? this.promotedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      jobTitle: jobTitle ?? this.jobTitle,
      companyName: companyName ?? this.companyName,
      location: location ?? this.location,
      withdrawPendingUntil: withdrawPendingUntil ?? this.withdrawPendingUntil,
      job: job ?? this.job,
    );
  }

  // ---------- JSON ----------

  /// Factory that accepts snake_case keys as returned by Laravel.
  factory AppliedJob.fromJson(Map<String, dynamic> json) {
    DateTime? _dt(dynamic v) {
      final s = v?.toString();
      if (s == null || s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    String _str(dynamic v, [String fallback = '']) =>
        (v == null) ? fallback : v.toString();

    int? _intN(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }

    int _int(dynamic v) {
      if (v is int) return v;
      return int.parse(v.toString());
    }

    return AppliedJob(
      id: _int(json['id']),
      userId: _int(json['user_id']),
      jobId: _int(json['job_id']),
      status: _str(json['status']),
      shortlistedAt: _dt(json['shortlisted_at']),
      approvedAt: _dt(json['approved_at']),
      promotedAt: _dt(json['promoted_at']),
      shortlistedBy: _intN(json['shortlisted_by']),
      approvedBy: _intN(json['approved_by']),
      promotedBy: _intN(json['promoted_by']),
      createdAt: _dt(json['created_at']),
      updatedAt: _dt(json['updated_at']),

      // UI-only: accept if present (e.g., from local cache), else null
      jobTitle: json['job_title']?.toString(),
      companyName: json['company_name']?.toString(),
      location: json['location']?.toString(),
      withdrawPendingUntil: _dt(json['withdraw_pending_until']),
      job: null, // never persisted
    );
  }

  /// Serialize for local cache (SharedPreferences).
  /// Uses snake_case keys to stay consistent with Laravel payloads.
  ///
  /// NOTE: We include UI-only fields here intentionally so your offline cache
  /// can render without refetching job details. If you want a DB-only payload
  /// for API writes, use `toApiPayload()` below.
  Map<String, dynamic> toJson() {
    String? _iso(DateTime? d) => d?.toIso8601String();

    return {
      // core
      'id': id,
      'user_id': userId,
      'job_id': jobId,
      'status': status,
      'shortlisted_at': _iso(shortlistedAt),
      'approved_at': _iso(approvedAt),
      'promoted_at': _iso(promotedAt),
      'shortlisted_by': shortlistedBy,
      'approved_by': approvedBy,
      'promoted_by': promotedBy,
      'created_at': _iso(createdAt),
      'updated_at': _iso(updatedAt),

      // ui-only (cache-friendly; remove if you don't want them cached)
      'job_title': jobTitle,
      'company_name': companyName,
      'location': location,
      'withdraw_pending_until': _iso(withdrawPendingUntil),
      // 'job' intentionally omitted
    };
  }

  /// Minimal payload for API writes (table-only columns).
  Map<String, dynamic> toApiPayload() {
    String? _iso(DateTime? d) => d?.toIso8601String();
    return {
      'user_id': userId,
      'job_id': jobId,
      'status': status,
      'shortlisted_at': _iso(shortlistedAt),
      'approved_at': _iso(approvedAt),
      'promoted_at': _iso(promotedAt),
      'shortlisted_by': shortlistedBy,
      'approved_by': approvedBy,
      'promoted_by': promotedBy,
      // created_at / updated_at are typically handled server-side
    };
  }

  // ---------- List helpers for SharedPreferences ----------

  static List<AppliedJob> listFromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map((m) => AppliedJob.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }
    return <AppliedJob>[];
  }

  static String listToJsonString(List<AppliedJob> items) {
    final list = items.map((e) => e.toJson()).toList();
    return jsonEncode(list);
  }

  @override
  String toString() =>
      'AppliedJob(id: $id, userId: $userId, jobId: $jobId, status: $status, '
          'shortlistedAt: $shortlistedAt, approvedAt: $approvedAt, promotedAt: $promotedAt, '
          'shortlistedBy: $shortlistedBy, approvedBy: $approvedBy, promotedBy: $promotedBy, '
          'createdAt: $createdAt, updatedAt: $updatedAt, '
          'jobTitle: $jobTitle, companyName: $companyName, location: $location, '
          'withdrawPendingUntil: $withdrawPendingUntil)';
}

/// Optional enum for typed status handling in UI/business logic.
/// Extend with whatever statuses your backend uses.
enum JobApplicationStatus {
  pending,
  shortlisted,
  approved,
  promoted,
  rejected,
  withdrawn,
  unknown,
}

extension JobApplicationStatusX on JobApplicationStatus {
  static JobApplicationStatus parse(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'pending':
        return JobApplicationStatus.pending;
      case 'shortlisted':
        return JobApplicationStatus.shortlisted;
      case 'approved':
        return JobApplicationStatus.approved;
      case 'promoted':
        return JobApplicationStatus.promoted;
      case 'rejected':
        return JobApplicationStatus.rejected;
      case 'withdrawn':
        return JobApplicationStatus.withdrawn;
      default:
        return JobApplicationStatus.unknown;
    }
  }

  String get value {
    switch (this) {
      case JobApplicationStatus.pending:
        return 'pending';
      case JobApplicationStatus.shortlisted:
        return 'shortlisted';
      case JobApplicationStatus.approved:
        return 'approved';
      case JobApplicationStatus.promoted:
        return 'promoted';
      case JobApplicationStatus.rejected:
        return 'rejected';
      case JobApplicationStatus.withdrawn:
        return 'withdrawn';
      case JobApplicationStatus.unknown:
        return 'unknown';
    }
  }
}
