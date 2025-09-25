import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../models/bmu_notifications.dart';
import '../../providers/bmu_notification_provider.dart';


class BMUNotificationsTab extends ConsumerWidget {
  const BMUNotificationsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(bmuNotificationProvider);
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    if (notifications.isEmpty) {
      return Center(
        child: Text(
          "No notifications yet",
          style: text.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
        ),
      );
    }

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[notifications.length - 1 - index];
          final isRead = notification.isRead;

          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 300),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: GestureDetector(
                  onTap: () {
                    ref
                        .read(bmuNotificationProvider.notifier)
                        .markAsRead(notification.id);

                    _showNotificationSheet(
                      context,
                      notification.title,
                      notification.body,
                      notification.timestamp,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isRead
                          ? cs.surface
                          : cs.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: cs.primary,
                          child: Icon(
                            _iconForType(notification.type),
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notification.title,
                                style: text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isRead
                                      ? cs.onSurfaceVariant
                                      : cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notification.body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTimestamp(notification.timestamp),
                          style: text.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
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

  IconData _iconForType(BMUNotificationType type) {
    switch (type) {
      case BMUNotificationType.timesheet:
        return Icons.schedule;
      case BMUNotificationType.payment:
        return Icons.credit_card;
      case BMUNotificationType.login:
        return Icons.login;
      case BMUNotificationType.logout:
        return Icons.logout;
    }
  }

  void _showNotificationSheet(
      BuildContext context,
      String title,
      String body,
      DateTime timestamp,
      ) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(title,
                style:
                text.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(body, style: text.bodyMedium),
            const SizedBox(height: 16),
            Text(
              "Received ${_formatTimestamp(timestamp)}",
              style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }
}
