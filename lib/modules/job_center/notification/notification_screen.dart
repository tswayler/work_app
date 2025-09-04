import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../models/notification.dart';
import '../providers/notification_provider.dart';
import 'notifications_tab.dart';  // Import the NotificationsTab widget
import 'support_tab.dart';       // Import the SupportTab widget

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationProvider).notification;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(160), // Increased height for tab bar
          child: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: Colors.teal.shade800,
            elevation: 0,
            flexibleSpace: Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 50),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withOpacity(0.1),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Inbox",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cocogoose',
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            bottom: const TabBar(
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey,
              labelStyle: TextStyle(
                fontFamily: 'CreatoDisplay',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              tabs: [
                Tab(text: "Notifications"),
                Tab(text: "Support"),
              ],
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            NotificationsTab(),  // Use the NotificationsTab
            SupportTab(),        // Use the SupportTab
          ],
        ),
      ),
    );
  }
}

extension on List<AppNotification> {
   get notification => null;
}
