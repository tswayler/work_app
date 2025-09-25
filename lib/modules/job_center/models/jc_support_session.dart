import 'jc_chat_message.dart';

/// Session lifecycle
enum JCSupportStatus { active, solved, escalated }

class JCSupportSession {
  final String id;
  final String issueId;       // main issue
  final String issueTitle;    // user-friendly title
  final String? subIssueId;   // optional: chosen sub-issue
  final String userName;
  final String phoneNumber;
  final List<JCChatMessage> messages;
  final DateTime createdAt;
  final DateTime? closedAt;

  final JCSupportStatus status;
  bool get isActive => status == JCSupportStatus.active;
  final bool? userSatisfied;

  JCSupportSession({
    required this.id,
    required this.issueId,
    required this.issueTitle,
    this.subIssueId,
    required this.userName,
    required this.phoneNumber,
    this.messages = const [],
    DateTime? createdAt,
    this.closedAt,
    this.status = JCSupportStatus.active,
    this.userSatisfied,
  }) : createdAt = createdAt ?? DateTime.now();

  JCSupportSession copyWith({
    String? id,
    String? issueId,
    String? issueTitle,
    String? subIssueId,
    String? userName,
    String? phoneNumber,
    List<JCChatMessage>? messages,
    DateTime? createdAt,
    DateTime? closedAt,
    JCSupportStatus? status,
    bool? userSatisfied,
  }) {
    return JCSupportSession(
      id: id ?? this.id,
      issueId: issueId ?? this.issueId,
      issueTitle: issueTitle ?? this.issueTitle,
      subIssueId: subIssueId ?? this.subIssueId,
      userName: userName ?? this.userName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      messages: messages ?? this.messages,
      createdAt: createdAt ?? this.createdAt,
      closedAt: closedAt ?? this.closedAt,
      status: status ?? this.status,
      userSatisfied: userSatisfied ?? this.userSatisfied,
    );
  }

  /// ✅ Serialize to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'issueId': issueId,
    'issueTitle': issueTitle,
    'subIssueId': subIssueId,
    'userName': userName,
    'phoneNumber': phoneNumber,
    'messages': messages.map((m) => m.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'closedAt': closedAt?.toIso8601String(),
    'status': status.name,
    'userSatisfied': userSatisfied,
  };

  /// ✅ Deserialize from JSON
  factory JCSupportSession.fromJson(Map<String, dynamic> json) {
    return JCSupportSession(
      id: json['id'] as String,
      issueId: json['issueId'] as String,
      issueTitle: json['issueTitle'] as String,
      subIssueId: json['subIssueId'] as String?,
      userName: json['userName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      messages: (json['messages'] as List<dynamic>)
          .map((m) => JCChatMessage.fromJson(m as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      closedAt: json['closedAt'] != null
          ? DateTime.tryParse(json['closedAt'])
          : null,
      status: JCSupportStatus.values.firstWhere(
            (s) => s.name == json['status'],
        orElse: () => JCSupportStatus.active,
      ),
      userSatisfied: json['userSatisfied'] as bool?,
    );
  }
}
