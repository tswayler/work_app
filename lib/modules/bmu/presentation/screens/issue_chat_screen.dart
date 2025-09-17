import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../providers/bmu_support_provider.dart';
import '../../models/bmu_chat_message.dart';
import '../../models/bmu_support_session.dart';
import '../../service/support_bot_service.dart';

class IssueChatScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const IssueChatScreen({super.key, required this.sessionId});

  @override
  ConsumerState<IssueChatScreen> createState() => _IssueChatScreenState();
}

class _IssueChatScreenState extends ConsumerState<IssueChatScreen> {
  final TextEditingController _controller = TextEditingController();

  void _sendMessage(String text, {bool fromChip = false}) {
    if (text.trim().isEmpty) return;

    final notifier = ref.read(supportSessionProvider.notifier);

    // Save user message
    notifier.addMessage(widget.sessionId, ChatMessage(text: text, isUser: true));

    // Generate bot reply
    Future.delayed(const Duration(milliseconds: 400), () {
      final sessions = ref.read(supportSessionProvider);
      final session = sessions.firstWhere((s) => s.id == widget.sessionId);

      final replies = SupportBotService.handleUserReply(session.issue, text);

      for (final reply in replies) {
        notifier.addMessage(widget.sessionId, reply);
      }
    });

    if (!fromChip) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sessions = ref.watch(supportSessionProvider);

    final session = sessions.firstWhere(
          (s) => s.id == widget.sessionId,
      orElse: () => SupportSession(
        id: widget.sessionId,
        issue: "Unknown",
        userName: "",
        phoneNumber: "",
        messages: const [],
        isActive: false,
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
              "Support Chat",
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: cs.onPrimary,
              ),
            ),
            Text(
              session.issue,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w400,
                fontSize: 13,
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
              ref.read(supportSessionProvider.notifier).closeSession(widget.sessionId);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔹 Messages list
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: session.messages.length,
              itemBuilder: (context, index) {
                final msg = session.messages[session.messages.length - 1 - index];
                final isUser = msg.isUser;

                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isUser ? cs.primary : cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(20).copyWith(
                              bottomRight:
                              isUser ? Radius.zero : const Radius.circular(20),
                              bottomLeft:
                              isUser ? const Radius.circular(20) : Radius.zero,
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

                        // 🔹 Quick reply chips if needed
                        if (!isUser) _buildQuickReplies(session.issue, msg.text, cs),
                      ],
                    ),
                  ),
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

  /// Build quick reply chips (from SupportBotService.issueOptions)
  Widget _buildQuickReplies(String category, String botText, ColorScheme cs) {
    final options = SupportBotService.issueOptions[category];
    if (options == null) return const SizedBox.shrink();

    // We only want chips when the bot is prompting selection
    if (!botText.toLowerCase().contains("choose one")) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 8,
        children: options.map((opt) {
          return ActionChip(
            label: Text(
              opt,
              style: GoogleFonts.inter(color: cs.onPrimary, fontSize: 13),
            ),
            backgroundColor: cs.primary,
            onPressed: () => _sendMessage(opt, fromChip: true),
          );
        }).toList(),
      ),
    );
  }
}
