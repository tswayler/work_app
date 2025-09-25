import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bmu_support_session.dart';
import '../models/bmu_chat_message.dart';

class SupportSessionNotifier extends StateNotifier<List<SupportSession>> {
  SupportSessionNotifier() : super([]);

  void startSession(SupportSession session) {
    state = [...state, session];
  }

  void addMessage(String sessionId, ChatMessage message) {
    state = state.map((s) {
      if (s.id == sessionId) {
        return s.copyWith(messages: [...s.messages, message]);
      }
      return s;
    }).toList();
  }

  /// Mark a session as fully closed (no matter what status it had)
  void closeSession(String sessionId) {
    state = state.map((s) {
      if (s.id == sessionId) {
        return s.copyWith(
          status: SupportStatus.solved, // ✅ use status instead of isActive
          closedAt: DateTime.now(),
        );
      }
      return s;
    }).toList();
  }

  /// Explicitly mark session as solved (user tapped 👍)
  void markSolved(String sessionId) {
    state = state.map((s) {
      if (s.id == sessionId) {
        return s.copyWith(
          status: SupportStatus.solved,
          userSatisfied: true,
          closedAt: DateTime.now(),
        );
      }
      return s;
    }).toList();
  }

  /// Explicitly mark session as escalated (user tapped 👎)
  void markEscalated(String sessionId) {
    state = state.map((s) {
      if (s.id == sessionId) {
        return s.copyWith(
          status: SupportStatus.escalated,
          userSatisfied: false,
          closedAt: DateTime.now(),
        );
      }
      return s;
    }).toList();
  }

  void removeSession(String sessionId) {
    state = state.where((s) => s.id != sessionId).toList();
  }
}

final supportSessionProvider =
StateNotifierProvider<SupportSessionNotifier, List<SupportSession>>(
      (ref) => SupportSessionNotifier(),
);
