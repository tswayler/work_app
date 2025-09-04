import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stacked_notification_cards/stacked_notification_cards.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final List<NotificationCard> notifications = [
      NotificationCard(
        title: 'Payment Received',
        subtitle: 'Your payment of \$100.00 has been processed.',
        date: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotificationCard(
        title: 'New Message',
        subtitle: 'You have a new message from your coordinator.',
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      NotificationCard(
        title: 'Profile Updated',
        subtitle: 'Your profile details have been updated successfully.',
        date: DateTime.now().subtract(const Duration(days: 3)),
      ),
      NotificationCard(
        title: 'New Announcement',
        subtitle: 'Check out the latest update in the app.',
        date: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        title: Text(
          'Notifications',
          style: textTheme.titleMedium?.copyWith(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Container(
        color: colorScheme.surface,
        padding: const EdgeInsets.all(16.0),
        child: StackedNotificationCards(
          notificationCards: notifications,
          cardColor: theme.cardColor,
          notificationCardTitle: 'Notifications',
          clearAllStacked: Text(
            'Clear All',
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: colorScheme.error,
            ),
          ),
          cardClearButton: Text(
            'Clear',
            style: GoogleFonts.roboto(
              fontSize: 12,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          cardViewButton: Text(
            'View',
            style: GoogleFonts.roboto(
              fontSize: 12,
              color: theme.colorScheme.secondary,
            ),
          ),
          actionTitle: Text(
            'Actions',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          showLessAction: Text(
            'Show Less',
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          clearAllNotificationsAction: TextButton(
            onPressed: () {
              debugPrint("All notifications cleared");
            },
            child: Text(
              "Clear All",
              style: TextStyle(color: colorScheme.primary),
            ),
          ),
          onTapClearAll: () {
            debugPrint("All notifications cleared via clear all button");
          },
          onTapClearCallback: (index) {
            debugPrint("Cleared notification at index: $index");
          },
          onTapViewCallback: (index) {
            debugPrint("Viewed notification at index: $index");
          },
        ),
      ),
    );
  }
}
