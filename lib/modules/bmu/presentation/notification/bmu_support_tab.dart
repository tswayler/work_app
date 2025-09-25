import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../providers/bmu_support_provider.dart';

class BMUSupportTab extends ConsumerWidget {
  const BMUSupportTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(supportSessionProvider);
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    if (sessions.isEmpty) {
      return Center(
        child: Text(
          "No support sessions yet",
          style: text.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
        ),
      );
    }

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sessions.length,
        itemBuilder: (context, index) {
          final session = sessions[sessions.length - 1 - index]; // newest first
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 350),
            child: SlideAnimation(
              verticalOffset: 40.0,
              child: FadeInAnimation(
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
                      ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: Image.asset(
                          "assets/bot.jpg", // ✅ replace with your asset
                          height: 48,
                          width: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => CircleAvatar(
                            radius: 24,
                            backgroundColor: cs.primary.withOpacity(0.1),
                            child: Icon(Icons.support_agent, color: cs.primary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // 🔹 Session Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Issue Title
                            Text(
                              session.issueTitle,
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),

                            // User details preview
                            Text(
                              "${session.userName} • ${session.phoneNumber}",
                              style: text.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Last message preview
                            if (session.messages.isNotEmpty)
                              Text(
                                session.messages.last.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              )
                            else
                              Text(
                                "No messages yet",
                                style: text.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                      ),

                      // 🔹 Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: session.isActive
                              ? Colors.green.withOpacity(0.15)
                              : cs.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          session.isActive ? "Active" : "Closed",
                          style: text.labelMedium?.copyWith(
                            color:
                            session.isActive ? Colors.green : cs.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
