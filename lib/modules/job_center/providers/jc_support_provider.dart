// lib/modules/job_center/providers/jc_support_provider.dart

import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/jc_support_session.dart';
import '../models/jc_chat_message.dart';
import '../service/jc_support_bot_service.dart';

class JCSupportNotifier extends StateNotifier<List<JCSupportSession>> {
  JCSupportNotifier() : super([]) {
    _loadFromPrefs();
  }

  static const _storageKey = 'jc_support_sessions';

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = state.map((s) => s.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(sessionsJson));
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      state = decoded
          .map((e) => JCSupportSession.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  @override
  set state(List<JCSupportSession> value) {
    super.state = value;
    _saveToPrefs(); // persist on every state change
  }

  /// Start a new session
  void startSession({
    required String sessionId,
    required String issueId,
    required String issueTitle,
    required String userName,
    required String phoneNumber,
  }) {
    final session = JCSupportSession(
      id: sessionId,
      issueId: issueId,
      issueTitle: issueTitle,
      userName: userName,
      phoneNumber: phoneNumber,
      messages: [],
    );

    final botMessages = JCSupportBotService.startConversation(session);

    state = [
      ...state,
      session.copyWith(messages: botMessages),
    ];
  }

  /// Add a new message to a session
  void addMessage(String sessionId, JCChatMessage message) {
    state = [
      for (final s in state)
        if (s.id == sessionId)
          s.copyWith(messages: [...s.messages, message])
        else
          s,
    ];
  }

  /// Mark session as solved
  void markSolved(String sessionId) {
    state = [
      for (final s in state)
        if (s.id == sessionId)
          s.copyWith(
            status: JCSupportStatus.solved,
            userSatisfied: true,
            closedAt: DateTime.now(),
          )
        else
          s,
    ];
  }

  /// Mark session as escalated
  void markEscalated(String sessionId) {
    state = [
      for (final s in state)
        if (s.id == sessionId)
          s.copyWith(
            status: JCSupportStatus.escalated,
            userSatisfied: false,
            closedAt: DateTime.now(),
          )
        else
          s,
    ];
  }

  /// Close a session
  void closeSession(String sessionId) {
    state = [
      for (final s in state)
        if (s.id == sessionId)
          s.copyWith(
            status: JCSupportStatus.solved,
            closedAt: DateTime.now(),
          )
        else
          s,
    ];
  }
}

/// Global provider
final jcSupportSessionProvider =
StateNotifierProvider<JCSupportNotifier, List<JCSupportSession>>(
      (ref) => JCSupportNotifier(),
);

/// Derived provider to count unread support messages
final jcUnreadCountProvider = Provider<int>((ref) {
  final sessions = ref.watch(jcSupportSessionProvider);

  return sessions.fold<int>(0, (count, session) {
    final unread =
        session.messages.where((m) => !m.isUser && !m.seen).length;
    return count + unread;
  });
});
