// lib/modules/work_abroad/notifications/widgets/notification_details_sheet.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../models/work_abroad_notifications.dart';

class NotificationDetailsSheet extends StatelessWidget {
  final WorkAbroadNotification notification;
  final String Function(DateTime) formatTimestamp;

  const NotificationDetailsSheet({
    super.key,
    required this.notification,
    required this.formatTimestamp,
  });

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final text = theme.textTheme;

    // 🔹 Timeline entries
    final entries = <_TimelineEntry>[
      _TimelineEntry(
        color: cs.primary,
        icon: Icons.access_time_rounded,
        label: "Received",
        value: formatTimestamp(notification.timestamp),
      ),
      _TimelineEntry(
        color: cs.primary,
        icon: Icons.notifications_rounded,
        label: "Notification",
        value: "${notification.title}\n${notification.body}",
      ),
    ];

    if (notification.metadata?['jobId'] != null) {
      entries.add(
        _TimelineEntry(
          color: cs.secondary,
          icon: Icons.work_rounded,
          label: "Job ID",
          value: "#${notification.metadata!['jobId']}",
        ),
      );
    }

    if (notification.metadata?['cvFile'] != null) {
      entries.add(
        _TimelineEntry(
          color: cs.tertiary,
          icon: Icons.description_rounded,
          label: "CV File",
          value: notification.metadata!['cvFile'],
        ),
      );
    }

    return CupertinoPopupSurface(
      isSurfacePainted: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: screenH * 0.65),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cs.surface, // ✅ Always use themed surface
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🔹 Drag handle
            Container(
              width: 60,
              height: 6,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: cs.onSurface.withOpacity(0.2),
                borderRadius: BorderRadius.circular(3),
              ),
            ),

            // 🔹 Timeline list
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: entries.length,
                separatorBuilder: (_, __) => Divider(
                  color: cs.outlineVariant,
                  height: 20,
                ),
                itemBuilder: (_, index) {
                  final e = entries[index];
                  final isFirst = index == 0;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Dot + connector line
                      Column(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: e.color.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(e.icon, size: 18, color: e.color),
                          ),
                          if (index != entries.length - 1)
                            Container(
                              width: 2,
                              height: 32,
                              color: cs.outlineVariant,
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),

                      // Text
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.label.toUpperCase(),
                              style: isFirst
                                  ? text.labelSmall?.copyWith(
                                color: cs.onSurface.withOpacity(0.7),
                              )
                                  : text.labelLarge,
                            ),
                            const SizedBox(height: 6),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Text(
                                e.value,
                                key: ValueKey(e.value),
                                style: text.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // 🔹 Close button (primary color)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                ),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                label: const Text("Close"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineEntry {
  final Color color;
  final IconData icon;
  final String label;
  final String value;

  _TimelineEntry({
    required this.color,
    required this.icon,
    required this.label,
    required this.value,
  });
}
