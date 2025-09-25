// lib/modules/job_center/presentation/screens/jc_issue_chat_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/jc_support_provider.dart';
import '../../models/jc_chat_message.dart';
import '../../models/jc_support_session.dart';
import '../../service/jc_support_bot_service.dart';
import '../../data/jc_support_issues.dart';

class JCIssueChatScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const JCIssueChatScreen({super.key, required this.sessionId});

  @override
  ConsumerState<JCIssueChatScreen> createState() => _JCIssueChatScreenState();
}

class _JCIssueChatScreenState extends ConsumerState<JCIssueChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _botTyping = false;
  final Set<int> _consumedOptionIndexes = {}; // track inline options

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(String text, {bool fromChip = false, int? optionIndex}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final notifier = ref.read(jcSupportSessionProvider.notifier);

    // Save the user message (keep emoji if present)
    notifier.addMessage(widget.sessionId, JCChatMessage(text: trimmed, isUser: true));
    _scrollToBottom();

    // Mark inline options consumed (hide chips)
    if (optionIndex != null) {
      setState(() => _consumedOptionIndexes.add(optionIndex));
    }

    // Normalize emoji → text for bot
    String botInput = trimmed;
    if (trimmed == '👍') botInput = 'yes';
    if (trimmed == '👎') botInput = 'no';

    // Update session status instantly + show confirmation
    if (botInput == 'yes') {
      notifier.markSolved(widget.sessionId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("✅ Session marked as solved"),
          backgroundColor: Colors.green.shade600,
          duration: const Duration(seconds: 2),
        ),
      );
    } else if (botInput == 'no') {
      notifier.markEscalated(widget.sessionId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("⚠️ Session escalated to human support"),
          backgroundColor: Colors.orange.shade700,
          duration: const Duration(seconds: 2),
        ),
      );
    }


    final sessions = ref.read(jcSupportSessionProvider);

    final session = sessions.firstWhere(
          (s) => s.id == widget.sessionId,
      orElse: () => JCSupportSession(
        id: widget.sessionId,
        issueId: "unknown",
        issueTitle: "Unknown Issue",
        userName: "",
        phoneNumber: "",
        messages: const [],
        status: JCSupportStatus.escalated,
      ),
    );

    final replies = JCSupportBotService.handleUserReply(session, botInput);
    _simulateBotReplies(replies, notifier);

    if (!fromChip) _controller.clear();
  }

  Future<void> _simulateBotReplies(
      List<JCChatMessage> replies,
      dynamic notifier,
      ) async {
    for (final reply in replies) {
      setState(() => _botTyping = true);
      _scrollToBottom();

      await Future.delayed(const Duration(seconds: 2));

      setState(() => _botTyping = false);
      notifier.addMessage(widget.sessionId, reply);

      // 🔹 If satisfaction prompt, force rebuild so chips appear immediately
      if (_looksLikeSatisfactionPrompt(reply.text)) {
        setState(() {});
        _scrollToBottom();
      }

      await Future.delayed(const Duration(milliseconds: 250));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sessions = ref.watch(jcSupportSessionProvider);

    final session = sessions.firstWhere(
          (s) => s.id == widget.sessionId,
      orElse: () => JCSupportSession(
        id: widget.sessionId,
        issueId: "unknown",
        issueTitle: "Unknown Issue",
        userName: "",
        phoneNumber: "",
        messages: const [],
        status: JCSupportStatus.escalated,
      ),
    );

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.primary,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Job Center Support",
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: cs.onPrimary,
              ),
            ),
            Text(
              session.issueTitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: cs.onPrimary.withOpacity(0.8),
              ),
            ),
          ],
        ),
        iconTheme: IconThemeData(color: cs.onPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              ref.read(jcSupportSessionProvider.notifier).closeSession(widget.sessionId);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: session.messages.length + (_botTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_botTyping && index == 0) return _buildTypingBubble(cs);

                final msgIndex = _botTyping ? index - 1 : index;
                final msg = session.messages[session.messages.length - 1 - msgIndex];
                final isUser = msg.isUser;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment:
                  isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                  children: [
                    if (!isUser) _buildAvatar(cs, false),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isUser ? cs.primary : cs.surfaceVariant,
                              borderRadius: BorderRadius.circular(20).copyWith(
                                bottomRight: isUser
                                    ? Radius.zero
                                    : const Radius.circular(20),
                                bottomLeft: isUser
                                    ? const Radius.circular(20)
                                    : Radius.zero,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              msg.text,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: isUser ? cs.onPrimary : cs.onSurface,
                              ),
                            ),
                          ),

                          // ----- Inline options -----
                          if (!isUser &&
                              !_consumedOptionIndexes.contains(msgIndex) &&
                              _looksLikeSubIssuePrompt(msg.text))
                            _buildSubIssueChips(session.issueId, cs, msgIndex),

                          if (!isUser &&
                              !_consumedOptionIndexes.contains(msgIndex) &&
                              _looksLikeSatisfactionPrompt(msg.text))
                            _buildSatisfactionChips(cs, msgIndex),
                        ],
                      ),
                    ),
                    if (isUser) _buildAvatar(cs, true),
                  ],
                );
              },
            ),
          ),

          // Input
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: cs.surfaceVariant.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _controller,
                        textCapitalization: TextCapitalization.sentences,
                        style: Theme.of(context).textTheme.bodyLarge,
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: Theme.of(context).textTheme.bodyMedium,
                          border: InputBorder.none,
                        ),
                        onSubmitted: _sendMessage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: cs.primary,
                    radius: 24,
                    child: IconButton(
                      icon: Icon(Icons.send, color: cs.onPrimary, size: 20),
                      onPressed: () => _sendMessage(_controller.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Avatar
  Widget _buildAvatar(ColorScheme cs, bool isUser) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: isUser ? cs.primary : cs.secondary,
      child: Icon(
        isUser ? Icons.person : Icons.support_agent,
        color: cs.onPrimary,
        size: 16,
      ),
    );
  }

  /// Typing indicator (animated dots)
  Widget _buildTypingBubble(ColorScheme cs) {
    return Row(
      children: [
        _buildAvatar(cs, false),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: cs.surfaceVariant,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              _Dot(),
              SizedBox(width: 4),
              _Dot(),
              SizedBox(width: 4),
              _Dot(),
            ],
          ),
        ),
      ],
    );
  }

  /// Heuristics to detect prompts
  bool _looksLikeSatisfactionPrompt(String text) {
    final t = text.toLowerCase();
    return t.contains('did this solve') ||
        t.contains('was this helpful') ||
        t.contains('👍') ||
        t.contains('👎');
  }

  bool _looksLikeSubIssuePrompt(String text) {
    final t = text.toLowerCase();
    return t.contains('choose one of the options') ||
        t.contains('select an option') ||
        t.contains('pick one');
  }

  /// Sub-issue chips
  Widget _buildSubIssueChips(String issueId, ColorScheme cs, int msgIndex) {
    final issue = jcSupportIssues.firstWhere(
          (i) => i.id == issueId,
      orElse: () => JCSupportIssue(id: "unknown", title: "Unknown", options: []),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 8),
      child: Wrap(
        spacing: 8,
        children: issue.options.map((opt) {
          return ActionChip(
            label: Text(
              opt.title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: cs.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: cs.primary,
            onPressed: () =>
                _sendMessage(opt.id, fromChip: true, optionIndex: msgIndex),
          );
        }).toList(),
      ),
    );
  }

  /// Satisfaction chips
  Widget _buildSatisfactionChips(ColorScheme cs, int msgIndex) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 8),
      child: Wrap(
        spacing: 8,
        children: [
          ActionChip(
            label: Text(
              "👍 Yes",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: cs.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.green,
            onPressed: () =>
                _sendMessage("👍", fromChip: true, optionIndex: msgIndex),
          ),
          ActionChip(
            label: Text(
              "👎 No",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: cs.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.red,
            onPressed: () =>
                _sendMessage("👎", fromChip: true, optionIndex: msgIndex),
          ),
        ],
      ),
    );
  }
}

/// Animated dot for typing indicator
class _Dot extends StatefulWidget {
  const _Dot();

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
    ..repeat(reverse: true);
  late final Animation<double> _animation =
  Tween<double>(begin: 0.3, end: 1.0).animate(_controller);

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
