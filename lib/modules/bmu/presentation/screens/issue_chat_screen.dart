import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/bmu_support_issue.dart';
import '../../providers/bmu_support_provider.dart';
import '../../models/bmu_chat_message.dart';
import '../../models/bmu_support_session.dart';
import '../../service/support_bot_service.dart';
import '../../data/bmu_support_issues.dart';

class IssueChatScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const IssueChatScreen({super.key, required this.sessionId});

  @override
  ConsumerState<IssueChatScreen> createState() => _IssueChatScreenState();
}

class _IssueChatScreenState extends ConsumerState<IssueChatScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _botTyping = false;

  // Track which messages still show options
  final Set<int> _consumedOptionIndexes = {};

  void _sendMessage(String text, {bool fromChip = false, int? optionIndex}) {
    if (text.trim().isEmpty) return;

    final notifier = ref.read(supportSessionProvider.notifier);

    // Save user message
    notifier.addMessage(widget.sessionId, ChatMessage(text: text, isUser: true));

    // If optionIndex was provided, mark it as consumed
    if (optionIndex != null) {
      setState(() {
        _consumedOptionIndexes.add(optionIndex);
      });
    }

    // Generate bot replies
    final sessions = ref.read(supportSessionProvider);
    final session = sessions.firstWhere((s) => s.id == widget.sessionId);
    final replies = SupportBotService.handleUserReply(session, text);

    _simulateBotReplies(replies, notifier);

    if (!fromChip) _controller.clear();
  }

  Future<void> _simulateBotReplies(
      List<ChatMessage> replies,
      dynamic notifier,
      ) async {
    for (final reply in replies) {
      setState(() => _botTyping = true);

      await Future.delayed(const Duration(seconds: 2));

      setState(() => _botTyping = false);
      notifier.addMessage(widget.sessionId, reply);

      await Future.delayed(const Duration(milliseconds: 300));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sessions = ref.watch(supportSessionProvider);

    final session = sessions.firstWhere(
          (s) => s.id == widget.sessionId,
      orElse: () => SupportSession(
        id: widget.sessionId,
        issueId: "unknown",
        issueTitle: "Unknown Issue",
        userName: "",
        phoneNumber: "",
        messages: const [],
        status: SupportStatus.escalated,
      ),
    );

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.primary,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Support Chat",
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: cs.onPrimary,
                )),
            Text(session.issueTitle,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w400,
                  fontSize: 13,
                  color: cs.onPrimary.withOpacity(0.8),
                )),
          ],
        ),
        iconTheme: IconThemeData(color: cs.onPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              ref.read(supportSessionProvider.notifier).closeSession(widget.sessionId);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: session.messages.length + (_botTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_botTyping && index == 0) {
                  return _buildTypingBubble(cs);
                }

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
                            margin:
                            const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isUser ? cs.primary : cs.surfaceContainerHighest,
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
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: isUser ? cs.onPrimary : cs.onSurface,
                              ),
                            ),
                          ),

                          // 🔹 Inline options under bot message
                          if (!isUser &&
                              !_consumedOptionIndexes.contains(msgIndex) &&
                              msg.text.toLowerCase().contains("choose one of the options"))
                            _buildSubIssueChips(session.issueId, cs, msgIndex),

                          if (!isUser &&
                              !_consumedOptionIndexes.contains(msgIndex) &&
                              msg.text.toLowerCase().contains("did this solve"))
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

          // 🔹 Input area
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _controller,
                        textCapitalization: TextCapitalization.sentences,
                        style: GoogleFonts.inter(fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: GoogleFonts.inter(color: cs.onSurfaceVariant),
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

  /// 🔹 Avatar widget
  Widget _buildAvatar(ColorScheme cs, bool isUser) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: isUser ? cs.primary : cs.secondary,
      child: Icon(
        isUser ? Icons.person : Icons.smart_toy,
        color: cs.onPrimary,
        size: 16,
      ),
    );
  }

  /// 🔹 Typing indicator bubble
  Widget _buildTypingBubble(ColorScheme cs) {
    return Row(
      children: [
        _buildAvatar(cs, false),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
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

  /// 🔹 Sub-issue chips
  Widget _buildSubIssueChips(String issueId, ColorScheme cs, int msgIndex) {
    final issue = supportIssues.firstWhere(
          (i) => i.id == issueId,
      orElse: () => SupportIssue(id: "unknown", title: "Unknown", options: []),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 8),
      child: Wrap(
        spacing: 8,
        children: issue.options.map((opt) {
          return ActionChip(
            label: Text(opt.title, style: GoogleFonts.inter(color: cs.onPrimary)),
            backgroundColor: cs.primary,
            onPressed: () =>
                _sendMessage(opt.id, fromChip: true, optionIndex: msgIndex),
          );
        }).toList(),
      ),
    );
  }

  /// 🔹 Satisfaction chips (👍/👎)
  Widget _buildSatisfactionChips(ColorScheme cs, int msgIndex) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 8),
      child: Wrap(
        spacing: 8,
        children: [
          ActionChip(
            label: Text("👍 Yes", style: GoogleFonts.inter(color: cs.onPrimary)),
            backgroundColor: cs.primary,
            onPressed: () =>
                _sendMessage("👍", fromChip: true, optionIndex: msgIndex),
          ),
          ActionChip(
            label: Text("👎 No", style: GoogleFonts.inter(color: cs.onPrimary)),
            backgroundColor: cs.error,
            onPressed: () =>
                _sendMessage("👎", fromChip: true, optionIndex: msgIndex),
          ),
        ],
      ),
    );
  }
}

/// 🔹 Animated dot
class _Dot extends StatefulWidget {
  const _Dot();

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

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
