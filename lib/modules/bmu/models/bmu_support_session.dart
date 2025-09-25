import 'bmu_chat_message.dart';

/// Session lifecycle
enum SupportStatus { active, solved, escalated }

class SupportSession {
  final String id;
  final String issueId;       // main issue
  final String issueTitle;    // human-friendly
  final String? subIssueId;   // optional: chosen sub-issue
  final String userName;
  final String phoneNumber;
  final List<ChatMessage> messages;
  final DateTime createdAt;
  final DateTime? closedAt;

  // Session state
  final SupportStatus status;
  bool get isActive => status == SupportStatus.active;
  final bool? userSatisfied;

  SupportSession({
    required this.id,
    required this.issueId,
    required this.issueTitle,
    this.subIssueId,
    required this.userName,
    required this.phoneNumber,
    this.messages = const [],
    DateTime? createdAt,
    this.closedAt,
    this.status = SupportStatus.active,
    this.userSatisfied,
  }) : createdAt = createdAt ?? DateTime.now();

  SupportSession copyWith({
    String? id,
    String? issueId,
    String? issueTitle,
    String? subIssueId,
    String? userName,
    String? phoneNumber,
    List<ChatMessage>? messages,
    DateTime? createdAt,
    DateTime? closedAt,
    SupportStatus? status,
    bool? userSatisfied,
  }) {
    return SupportSession(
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
}
