// lib/modules/work_abroad/notifications/widgets/notification_details_sheet.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'; // ✅ to use ThemeData + colors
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

    // ✅ Grab colors & text styles from WorkAbroadTheme
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final text = theme.textTheme;

    // 🔹 Build entries manually instead of using FixedTimeline
    final entries = <_TimelineEntry>[
      _TimelineEntry(
        color: cs.outline, // brand-consistent grey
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
      isSurfacePainted: true,
      child: Container(
        constraints: BoxConstraints(maxHeight: screenH * 0.5),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🔹 Drag handle
            Container(
              width: 40,
              height: 5,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),

            // 🔹 Custom left-aligned list
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: entries.length,
                separatorBuilder: (_, __) => Divider(
                  color: cs.outlineVariant,
                  height: 16,
                ),
                itemBuilder: (_, index) {
                  final e = entries[index];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Dot + icon
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: e.color.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(e.icon, size: 16, color: e.color),
                      ),
                      const SizedBox(width: 12),

                      // Text
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.label.toUpperCase(),
                              style: text.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: cs.outline,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              e.value,
                              style: text.bodyMedium?.copyWith(
                                color: cs.onSurface,
                                fontSize: 16,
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

            const SizedBox(height: 20),

            // 🔹 Close button (uses themed FilledButton)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text("Close"),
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
