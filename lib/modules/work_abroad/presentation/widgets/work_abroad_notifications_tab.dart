import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class WorkAbroadNotificationsTab extends StatelessWidget {
  const WorkAbroadNotificationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> sampleNotifications = [
      {
        'title': 'Visa Interview Scheduled',
        'body': 'Your interview for Germany is on July 15.',
        'isRead': false,
        'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
      },
      {
        'title': 'Document Verified',
        'body': 'Your passport and transcripts have been approved.',
        'isRead': true,
        'timestamp': DateTime.now().subtract(const Duration(days: 1)),
      },
    ];

    return AnimationLimiter(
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
              children: List.generate(sampleNotifications.length, (index) {
                final notification =
                sampleNotifications[sampleNotifications.length - index - 1];

                return Column(
                  children: [
                    ListTile(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext dialogContext) {
                            return AlertDialog(
                              title: Text(notification['title']),
                              content: Text(notification['body']),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext),
                                  child: const Text("Close"),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      leading: const Icon(
                        Icons.flight_takeoff_rounded,
                        color: Colors.blueAccent,
                      ),
                      title: Text(
                        notification['title'],
                        style: TextStyle(
                          fontFamily: 'CreatoDisplay',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: notification['isRead']
                              ? Colors.grey
                              : Colors.black,
                          decoration: notification['isRead']
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        notification['body'],
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 14,
                          color: notification['isRead']
                              ? Colors.grey
                              : Colors.black,
                        ),
                      ),
                      trailing: Text(
                        _formatTimestamp(notification['timestamp']),
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      tileColor: notification['isRead']
                          ? Colors.white
                          : Colors.blue.withOpacity(0.08),
                    ),
                    if (index < sampleNotifications.length - 1)
                      Divider(color: Colors.grey.shade300, thickness: 0.5),
                  ],
                );
              }),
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
