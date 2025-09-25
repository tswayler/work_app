enum BMUNotificationType {
  timesheet,
  payment,
  login,
  logout,
}

class BMUNotification {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final BMUNotificationType type;
  final bool isRead;

  BMUNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.type,
    this.isRead = false,
  });

  BMUNotification copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? timestamp,
    BMUNotificationType? type,
    bool? isRead,
  }) {
    return BMUNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
    );
  }
}
