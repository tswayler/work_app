import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_provider.dart';
import '../models/jc_support_session.dart';
import '../providers/jc_support_provider.dart';

class SupportTab extends ConsumerWidget {
  const SupportTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final authState = ref.watch(jobCenterAuthProvider);
    final sessions = ref.watch(jcSupportSessionProvider);

    // 🔹 Hydration loader
    if (!authState.hydrated) {
      return const Center(child: CircularProgressIndicator());
    }

    // 🔹 Guest view
    if (!authState.isAuthenticated || authState.user == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 160,
              child: Lottie.asset('assets/animations/help.json'),
            ),
            const SizedBox(height: 20),
            const Text(
              "Log in to view support messages",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.push('/job-center/login'),
              child: const Text("Log In"),
            ),
          ],
        ),
      );
    }

    // 🔹 No support sessions
    if (sessions.isEmpty) {
      return Center(
        child: Text(
          "No support sessions yet",
          style: text.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
        ),
      );
    }

    // 🔹 Support sessions list
    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sessions.length,
        itemBuilder: (context, index) {
          final session = sessions[sessions.length - 1 - index]; // newest first
          final lastMsg = session.messages.isNotEmpty
              ? session.messages.last.text
              : "No messages yet";

          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 350),
            child: SlideAnimation(
              verticalOffset: 40.0,
              child: FadeInAnimation(
                child: InkWell(
                  onTap: () => context.push(
                    '/jobcenter/support/chat',
                    extra: {'sessionId': session.id},
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cs.outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🔹 Avatar
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: cs.primary.withOpacity(0.1),
                          backgroundImage: const AssetImage("assets/job_center_bot.jpg"),
                          child: const Icon(Icons.support_agent, color: Colors.blueGrey),
                        ),
                        const SizedBox(width: 12),

                        // 🔹 Session info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.issueTitle,
                                style: text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lastMsg,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 🔹 Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor(session.status, cs).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _statusLabel(session.status),
                            style: text.labelMedium?.copyWith(
                              color: _statusColor(session.status, cs),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _statusLabel(JCSupportStatus status) {
    switch (status) {
      case JCSupportStatus.active:
        return "Active";
      case JCSupportStatus.solved:
        return "Closed";
      case JCSupportStatus.escalated:
        return "Escalated";
    }
  }

  Color _statusColor(JCSupportStatus status, ColorScheme cs) {
    switch (status) {
      case JCSupportStatus.active:
        return Colors.green;
      case JCSupportStatus.solved:
        return cs.error; // red
      case JCSupportStatus.escalated:
        return Colors.orange;
    }
  }
}
