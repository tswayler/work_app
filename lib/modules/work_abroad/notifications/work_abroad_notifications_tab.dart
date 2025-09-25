// lib/modules/work_abroad/notifications/work_abroad_notifications_tab.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:timelines_plus/timelines_plus.dart';
import '../models/work_abroad_notifications.dart';
import '../providers/work_abroad_notifications_provider.dart';
import 'notification_details_sheet.dart';

class WorkAbroadNotificationsTab extends ConsumerWidget {
  const WorkAbroadNotificationsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(workAbroadNotificationsProvider);

    if (notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.notifications_off, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text(
              "No notifications yet",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return AnimationLimiter(
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final notification = notifications[notifications.length - index - 1];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: _NotificationCard(notification: notification),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  final WorkAbroadNotification notification;

  const _NotificationCard({required this.notification});

  IconData _iconForType(WorkAbroadNotificationType type) {
    switch (type) {
      case WorkAbroadNotificationType.jobApplication:
        return LucideIcons.briefcase;
      case WorkAbroadNotificationType.cvUpload:
        return LucideIcons.fileText;
      case WorkAbroadNotificationType.login:
        return LucideIcons.logIn;
      case WorkAbroadNotificationType.logout:
        return LucideIcons.logOut;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays}d ago';

    return DateFormat('d MMM').format(timestamp);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isUnread = !notification.isRead;

    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: Colors.redAccent,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        ref
            .read(workAbroadNotificationsProvider.notifier)
            .removeNotification(notification.id);
      },
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isUnread ? cs.primary : cs.outlineVariant,
            width: 1,
          ),
        ),
        elevation: 0,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: cs.primary.withOpacity(0.1),
            child: Icon(
              _iconForType(notification.type),
              color: cs.primary,
            ),
          ),
          title: Text(
            notification.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          subtitle: Text(notification.body,
              style: Theme.of(context).textTheme.bodyMedium),
          trailing: SizedBox(
            height: 48,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatTimestamp(notification.timestamp),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Icon(
                  isUnread ? LucideIcons.circle : LucideIcons.circleCheck,
                  color: isUnread ? cs.primary : cs.outline,
                  size: 16,
                ),
              ],
            ),
          ),
            onTap: () {
              ref
                  .read(workAbroadNotificationsProvider.notifier)
                  .markAsRead(notification.id);

              showCupertinoModalPopup(
                context: context,
                builder: (ctx) => NotificationDetailsSheet(
                  notification: notification,
                  formatTimestamp: _formatTimestamp,
                ),
              );
            }

        ),
      ),
    );
  }
}

/// Helper model for timeline entries
class _TimelineEntry {
  final Widget icon;
  final String label;
  final String value;

  _TimelineEntry({
    required this.icon,
    required this.label,
    required this.value,
  });
}
