import 'dart:convert';
import 'work_abroad_job_model.dart';

class AppliedJob {
  final int id;
  final int jobId;
  final int userId;
  final DateTime appliedAt;
  final String? status;

  // ➕ Fields the provider writes:
  final String jobTitle;
  final String companyName;
  final String location;

  /// ⏳ When set, this application is in a grace window and should look disabled/greyed.
  /// After this time passes, the provider will finalize the withdrawal and remove the item.
  final DateTime? withdrawPendingUntil;

  /// NOTE: Runtime/UI convenience only. NOT serialized.
  final WorkAbroadJobModel? job;

  const AppliedJob({
    required this.id,
    required this.jobId,
    required this.userId,
    required this.appliedAt,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    this.status,
    this.withdrawPendingUntil,
    this.job,
  });

  /// True when the grace window is active.
  bool get isWithdrawalPending =>
      withdrawPendingUntil != null &&
          withdrawPendingUntil!.isAfter(DateTime.now());

  AppliedJob copyWith({
    int? id,
    int? jobId,
    int? userId,
    DateTime? appliedAt,
    String? status,
    String? jobTitle,
    String? companyName,
    String? location,
    DateTime? withdrawPendingUntil,
    WorkAbroadJobModel? job,
  }) {
    return AppliedJob(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      userId: userId ?? this.userId,
      appliedAt: appliedAt ?? this.appliedAt,
      status: status ?? this.status,
      jobTitle: jobTitle ?? this.jobTitle,
      companyName: companyName ?? this.companyName,
      location: location ?? this.location,
      withdrawPendingUntil: withdrawPendingUntil ?? this.withdrawPendingUntil,
      job: job ?? this.job,
    );
  }

  factory AppliedJob.fromJson(Map<String, dynamic> json) {
    String _s(dynamic v) => (v is String) ? v : '';
    DateTime? _dt(dynamic v) {
      final s = v?.toString();
      if (s == null || s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    return AppliedJob(
      id: json['id'] as int,
      jobId: json['job_id'] as int,
      userId: json['user_id'] as int,
      appliedAt: DateTime.tryParse(json['applied_at']?.toString() ?? '') ??
          DateTime.now(),
      status: json['status'] as String?,
      jobTitle: _s(json['job_title']),
      companyName: _s(json['company_name']),
      location: _s(json['location']),
      withdrawPendingUntil: _dt(json['withdraw_pending_until']),
      job: null, // never persisted
    );
  }

  /// Serialize lightweight fields (exclude `job`).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'job_id': jobId,
      'user_id': userId,
      'applied_at': appliedAt.toIso8601String(),
      'status': status,
      'job_title': jobTitle,
      'company_name': companyName,
      'location': location,
      'withdraw_pending_until': withdrawPendingUntil?.toIso8601String(),
      // 'job' intentionally omitted
    };
  }

  // ---------- Helpers for storing lists in SharedPreferences ----------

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
      'AppliedJob(id: $id, jobId: $jobId, userId: $userId, title: $jobTitle, company: $companyName, location: $location, status: $status, appliedAt: $appliedAt, withdrawPendingUntil: $withdrawPendingUntil)';
}
