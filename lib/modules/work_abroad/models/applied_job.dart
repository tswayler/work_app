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
/// those locally, remove them from `toJson()`.
class AppliedJob {
  // ====== CORE PERSISTED FIELDS (mirror `job_applications`) ======
  final int id;
  final int userId;
  final int jobId;

  /// Raw status string from DB (e.g., "pending", "shortlisted", etc.)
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
  /// Convenience labels (populated by provider after joining with jobs).
  final String? jobTitle;     // from job.name
  final String? companyName;  // from job.category.name (or employer if you have it)
  final String? location;     // from job.country.name

  /// ⏳ When set, this application is in a grace window and should look disabled/greyed.
  /// After this time passes, the provider will finalize the withdrawal and remove the item.
  final DateTime? withdrawPendingUntil;

  /// Optional embedded job (runtime only, not serialized to API).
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
      withdrawPendingUntil != null && withdrawPendingUntil!.isAfter(DateTime.now());

  /// Optional typed status helper for cleaner UI logic.
  JobApplicationStatus get statusEnum => JobApplicationStatusX.parse(status);

  /// Terminal means the application is no longer “moving”: rejected/withdrawn/approved/promoted.
  bool get isTerminal {
    switch (statusEnum) {
      case JobApplicationStatus.rejected:
      case JobApplicationStatus.withdrawn:
      case JobApplicationStatus.approved:
      case JobApplicationStatus.promoted:
        return true;
      default:
        return false;
    }
  }

  /// Relative string for createdAt (Today / Yesterday / N days/weeks ago)
  String get createdRel {
    final d = createdAt;
    if (d == null) return '—';
    final diff = DateTime.now().difference(d);
    if (diff.inDays == 0) return 'today';
    if (diff.inDays == 1) return 'yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final w = (diff.inDays / 7).floor();
    return '$w ${w == 1 ? 'week' : 'weeks'} ago';
  }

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

  /// Handy shortcut for status transitions.
  AppliedJob copyWithStatus(String newStatus) => copyWith(status: newStatus);

  // ---------- JSON (Cache) ----------

  /// Factory that accepts snake_case keys as returned by Laravel — for **cache** payloads.
  /// (If you are parsing the API response with nested `job`, prefer `fromApi` below.)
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
      job: null, // never persisted in cache to avoid bloat (optional if you want)
    );
  }

  /// Serialize for local cache (SharedPreferences).
  /// Uses snake_case keys to stay consistent with Laravel payloads.
  ///
  /// NOTE: We include UI-only fields here intentionally so your offline cache
  /// can render without refetching job details. If you want a DB-only payload
  /// for API writes, use `toApiPayload()` instead.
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

  // ---------- JSON (API) ----------

  /// Factory for **API** payloads that include a nested `job` object:
  ///
  /// {
  ///   "id": 31352, "user_id": 35153, "job_id": 37, "status": "pending", ...,
  ///   "job": {
  ///     "id": 37, "name": "HVAC FABRICATOR",
  ///     "country": {"id": 183, "name": "Saudi Arabia"},
  ///     "category": {"id": 9, "name": "Manufacturing and Production"}
  ///   }
  /// }
  factory AppliedJob.fromApi(Map<String, dynamic> json) {
    final base = AppliedJob.fromJson(json);

    final jobMap = (json['job'] as Map?)?.cast<String, dynamic>();
    if (jobMap == null) return base;

    final country = (jobMap['country'] as Map?)?.cast<String, dynamic>();
    final category = (jobMap['category'] as Map?)?.cast<String, dynamic>();

    final jobTitle = (jobMap['name'] as String?) ?? base.jobTitle;
    final companyName = (category?['name'] as String?) ?? base.companyName;
    final location = (country?['name'] as String?) ?? base.location;

    // If you have a proper WorkAbroadJobModel.fromJson, you can populate it here:
    WorkAbroadJobModel? typedJob;
    try {
      // If your model supports partial JSON, keep; else leave null
      typedJob = WorkAbroadJobModel.fromJson(jobMap);
    } catch (_) {
      typedJob = null;
    }

    return base.copyWith(
      jobTitle: jobTitle,
      companyName: companyName,
      location: location,
      job: typedJob,
    );
  }

  /// Parse a list of API items (with nested jobs).
  static List<AppliedJob> listFromApi(dynamic json) {
    // Supports both raw decoded JSON map and direct list
    List dataList;
    if (json is Map<String, dynamic>) {
      dataList = (json['data']?['applications'] as List?) ?? const [];
    } else if (json is List) {
      dataList = json;
    } else {
      return const <AppliedJob>[];
    }
    return dataList
        .whereType<Map>()
        .map((m) => AppliedJob.fromApi(Map<String, dynamic>.from(m)))
        .toList();
  }

  // ---------- List helpers for SharedPreferences (cache) ----------

  static List<AppliedJob> listFromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((m) => AppliedJob.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }
    } catch (_) {}
    return const <AppliedJob>[];
  }

  static String listToJsonString(List<AppliedJob> items) {
    final list = items.map((e) => e.toJson()).toList();
    return jsonEncode(list);
  }

  // ---------- Equality & Hash ----------

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is AppliedJob &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              userId == other.userId &&
              jobId == other.jobId &&
              status == other.status &&
              _eqDT(shortlistedAt, other.shortlistedAt) &&
              _eqDT(approvedAt, other.approvedAt) &&
              _eqDT(promotedAt, other.promotedAt) &&
              shortlistedBy == other.shortlistedBy &&
              approvedBy == other.approvedBy &&
              promotedBy == other.promotedBy &&
              _eqDT(createdAt, other.createdAt) &&
              _eqDT(updatedAt, other.updatedAt) &&
              jobTitle == other.jobTitle &&
              companyName == other.companyName &&
              location == other.location &&
              _eqDT(withdrawPendingUntil, other.withdrawPendingUntil);

  @override
  int get hashCode =>
      id.hashCode ^
      userId.hashCode ^
      jobId.hashCode ^
      status.hashCode ^
      (shortlistedAt?.millisecondsSinceEpoch ?? 0) ^
      (approvedAt?.millisecondsSinceEpoch ?? 0) ^
      (promotedAt?.millisecondsSinceEpoch ?? 0) ^
      (shortlistedBy ?? 0) ^
      (approvedBy ?? 0) ^
      (promotedBy ?? 0) ^
      (createdAt?.millisecondsSinceEpoch ?? 0) ^
      (updatedAt?.millisecondsSinceEpoch ?? 0) ^
      (jobTitle?.hashCode ?? 0) ^
      (companyName?.hashCode ?? 0) ^
      (location?.hashCode ?? 0) ^
      (withdrawPendingUntil?.millisecondsSinceEpoch ?? 0);

  static bool _eqDT(DateTime? a, DateTime? b) =>
      a?.millisecondsSinceEpoch == b?.millisecondsSinceEpoch;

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
