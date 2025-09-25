import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bmu_chat_message.dart';
import '../models/bmu_support_session.dart';

class SupportNotifier extends StateNotifier<List<SupportSession>> {
  SupportNotifier() : super([]);

  /// Start a new session
  void startSession({
    required String issueId,
    required String issueTitle,
    required String userName,
    required String phoneNumber,
  }) {
    final newSession = SupportSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      issueId: issueId,
      issueTitle: issueTitle,
      userName: userName,
      phoneNumber: phoneNumber,
      messages: [
        ChatMessage(
          text: "Hello $userName 👋, let's talk about $issueTitle",
          isUser: false,
        ),
      ],
      status: SupportStatus.active, // ✅ session starts active
    );
    state = [...state, newSession];
  }

  /// Add a new chat message to a session
  void addMessage(String sessionId, ChatMessage message) {
    state = state.map((session) {
      if (session.id == sessionId) {
        return session.copyWith(messages: [...session.messages, message]);
      }
      return session;
    }).toList();
  }

  /// Close a session (default: solved)
  void closeSession(String sessionId) {
    state = state.map((session) {
      if (session.id == sessionId) {
        return session.copyWith(
          status: SupportStatus.solved, // ✅ mark closed properly
          closedAt: DateTime.now(),
        );
      }
      return session;
    }).toList();
  }

  /// Explicitly mark as solved (user 👍)
  void markSolved(String sessionId) {
    state = state.map((session) {
      if (session.id == sessionId) {
        return session.copyWith(
          status: SupportStatus.solved,
          userSatisfied: true,
          closedAt: DateTime.now(),
        );
      }
      return session;
    }).toList();
  }

  /// Explicitly mark as escalated (user 👎)
  void markEscalated(String sessionId) {
    state = state.map((session) {
      if (session.id == sessionId) {
        return session.copyWith(
          status: SupportStatus.escalated,
          userSatisfied: false,
          closedAt: DateTime.now(),
        );
      }
      return session;
    }).toList();
  }
}

final supportProvider =
StateNotifierProvider<SupportNotifier, List<SupportSession>>(
      (ref) => SupportNotifier(),
);
