import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:lottie/lottie.dart';
import '../auth/auth_state_notifier.dart';
import '../providers/notification_provider.dart'; // Adjust the path if needed

class NotificationsTab extends ConsumerWidget {
  const NotificationsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationProvider);
    final authStatus = ref.watch(authStateProvider);

    if (authStatus != AuthStatus.authenticated) {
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
          ],
        ),
      );
    }

    return notifications.isEmpty
        ? const Center(
      child: Text(
        "No notifications yet",
        style: TextStyle(
          fontFamily: 'CreatoDisplay',
          fontSize: 16,
        ),
      ),
    )
        : AnimationLimiter(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            children: AnimationConfiguration.toStaggeredList(
              duration: const Duration(milliseconds: 375),
              childAnimationBuilder: (widget) => SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(child: widget),
              ),
              children: List.generate(
                notifications.length,
                    (index) {
                  final notification = notifications[notifications.length - index - 1]; // Newest first
                  return Column(
                    children: [
                      ListTile(
                        onTap: () {
                          // Mark as read
                          ref.read(notificationProvider.notifier).updateNotification(notification.id);

                          showDialog(
                            context: context,
                            builder: (BuildContext dialogContext) {
                              return AlertDialog(
                                title: Text(notification.title),
                                content: Text(notification.body),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dialogContext),
                                    child: const Text("Close"),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        leading: const Icon(Icons.notifications_active_outlined, color: Colors.teal),
                        title: Text(
                          notification.title,
                          style: TextStyle(
                            fontFamily: 'CreatoDisplay',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: notification.isRead ? Colors.grey : Colors.black,
                            decoration: notification.isRead ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Text(
                          notification.body,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 14,
                            color: notification.isRead ? Colors.grey : Colors.black,
                          ),
                        ),
                        trailing: Text(
                          _formatTimestamp(notification.timestamp),
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        tileColor: notification.isRead
                            ? Colors.white
                            : Colors.teal.withOpacity(0.1),
                      ),
                      if (index < notifications.length - 1)
                        Divider(color: Colors.grey.shade300, thickness: 0.5),
                    ],
                  );
                },
              ),
            ),
          ),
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
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }
}
