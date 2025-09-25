import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_provider.dart';
import '../providers/auth_provider.dart'; // ✅ new persistent auth provider
import '../providers/notification_provider.dart';
import '../models/notification.dart';

class NotificationsTab extends ConsumerWidget {
  const NotificationsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationProvider);
    final authState = ref.watch(jobCenterAuthProvider); // ✅ persistent state
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // 🔹 Loader while hydrating
    if (!authState.hydrated) {
      return const Center(child: CircularProgressIndicator());
    }

    // 🔹 If not logged in
    if (!authState.isAuthenticated || authState.user == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 180,
              child: Lottie.asset('assets/animations/notification.json'),
            ),
            const SizedBox(height: 20),
            const Text(
              "Log in to view your notifications",
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'CreatoDisplay',
                color: Colors.grey,
              ),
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

    // 🔹 No notifications
    if (notifications.isEmpty) {
      return const Center(
        child: Text(
          "No notifications yet",
          style: TextStyle(
            fontFamily: 'CreatoDisplay',
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
      );
    }

    // 🔹 List of notifications
    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[notifications.length - index - 1];
          final isRead = notification.isRead;

          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 350),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: Dismissible(
                  key: ValueKey(notification.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    ref
                        .read(notificationProvider.notifier)
                        .removeNotification(notification.id);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Notification removed"),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: GestureDetector(
                    onTap: () {
                      ref
                          .read(notificationProvider.notifier)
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
                        boxShadow: [
                          if (!isRead)
                            BoxShadow(
                              color: cs.primary.withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 🔹 Icon bubble (based on type)
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cs.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _iconForType(notification.type),
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),

                          // 🔹 Texts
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
                                    color: isRead
                                        ? cs.onSurfaceVariant
                                        : cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // 🔹 Timestamp
                          Text(
                            _formatTimestamp(notification.timestamp),
                            style: text.labelSmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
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

  /// Choose icon based on notification type
  IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.cvUpload:
        return Icons.description_outlined;
      case NotificationType.jobApplication:
        return Icons.work_outline;
      case NotificationType.login:
        return Icons.login;
      case NotificationType.logout:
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
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        final screenH = MediaQuery.of(context).size.height;
        return Container(
          constraints: BoxConstraints(maxHeight: screenH * 0.7),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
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

              Text(
                title,
                style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    body,
                    style: text.bodyLarge?.copyWith(color: cs.onSurface),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Received ${_formatTimestamp(timestamp)}",
                style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ),
            ],
          ),
        );
      },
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
