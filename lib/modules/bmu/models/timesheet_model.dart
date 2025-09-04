// lib/modules/bmu/models/timesheet_model.dart
class Timesheet {
  final int userId;
  final String month;
  final String jobActivity;
  final int daysAtPost;
  final int daysAbsent;
  final int excessDaysAtPost;
  final String punctuality;
  final String attitude;
  final String supervisorRemarks;
  final String status;

  const Timesheet({
    required this.userId,
    required this.month,
    required this.jobActivity,
    required this.daysAtPost,
    required this.daysAbsent,
    required this.excessDaysAtPost,
    required this.punctuality,
    required this.attitude,
    required this.supervisorRemarks,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'month': month,
      'jobActivity': jobActivity,
      'daysAtPost': daysAtPost,
      'daysAbsent': daysAbsent,
      'excessDaysAtPost': excessDaysAtPost,
      'punctuality': punctuality,
      'attitude': attitude,
      'supervisorRemarks': supervisorRemarks,
      'status': status,
    };
  }

  factory Timesheet.fromMap(Map<String, dynamic> map) {
    return Timesheet(
      userId: map['userId'] ?? 0,
      month: map['month'] ?? '',
      jobActivity: map['jobActivity'] ?? '',
      daysAtPost: map['daysAtPost'] ?? 0,
      daysAbsent: map['daysAbsent'] ?? 0,
      excessDaysAtPost: map['excessDaysAtPost'] ?? 0,
      punctuality: map['punctuality'] ?? '',
      attitude: map['attitude'] ?? '',
      supervisorRemarks: map['supervisorRemarks'] ?? '',
      status: map['status'] ?? '',
    );
  }
}
