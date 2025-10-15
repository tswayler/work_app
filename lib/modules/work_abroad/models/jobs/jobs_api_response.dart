// lib/modules/work_abroad/models/jobs/jobs_api_response.dart
import 'jobs_data.dart';

class WorkAbroadJobsApiResponse {
  final int status;
  final String message;
  final JobsData data;

  const WorkAbroadJobsApiResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  // Coerce whatever "data" is into a Map<String, dynamic>
  static Map<String, dynamic> _coerceData(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw as Map);
    if (raw is List) return <String, dynamic>{'jobs': raw}; // wrap bare lists
    return <String, dynamic>{};
  }

  factory WorkAbroadJobsApiResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final dataMap = _coerceData(rawData);

    return WorkAbroadJobsApiResponse(
      status: (json['status'] is int)
          ? json['status'] as int
          : int.tryParse('${json['status'] ?? 0}') ?? 0,
      message: (json['message'] ?? '').toString(),
      data: JobsData.fromJson(dataMap),
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    'data': data.toJson(),
  };
}
