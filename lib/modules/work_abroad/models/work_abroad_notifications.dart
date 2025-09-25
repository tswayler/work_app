import 'package:uuid/uuid.dart';

enum WorkAbroadNotificationType {
  jobApplication,
  cvUpload,
  login,
  logout,
}

class WorkAbroadNotification {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final WorkAbroadNotificationType type;

  /// 🔹 Flexible field for optional metadata (jobId, cvFile, etc.)
  final Map<String, dynamic>? metadata;

  final bool isRead;

  WorkAbroadNotification({
    String? id,
    required this.title,
    required this.body,
    DateTime? timestamp,
    required this.type,
    this.metadata,
    this.isRead = false,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  WorkAbroadNotification copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? timestamp,
    WorkAbroadNotificationType? type,
    Map<String, dynamic>? metadata,
    bool? isRead,
  }) {
    return WorkAbroadNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      metadata: metadata ?? this.metadata,
      isRead: isRead ?? this.isRead,
    );
  }

  /// 🔹 Convert to JSON for persistence
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
      'metadata': metadata,
      'isRead': isRead,
    };
  }

  /// 🔹 Create from JSON
  factory WorkAbroadNotification.fromJson(Map<String, dynamic> json) {
    return WorkAbroadNotification(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      timestamp: DateTime.parse(json['timestamp']),
      type: WorkAbroadNotificationType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => WorkAbroadNotificationType.jobApplication,
      ),
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
      isRead: json['isRead'] ?? false,
    );
  }
}
