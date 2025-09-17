import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/bmu_notification_provider.dart';
import 'bmu_notifications_tab.dart';
import 'bmu_support_tab.dart';

class BMUNotificationsScreen extends ConsumerWidget {
  const BMUNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // pull notifications to keep provider active (not directly used here yet)
    ref.watch(bmuNotificationProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(160),
          child: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: cs.primary, // 👈 brand red from BMUTheme
            elevation: 0,
            flexibleSpace: Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 50),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cs.onPrimary.withOpacity(0.15),
                    ),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: cs.onPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Inbox",
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cocogoose',
                      color: cs.onPrimary, // 👈 white on brand red
                    ),
                  ),
                ],
              ),
            ),
            bottom: TabBar(
              indicatorColor: cs.onPrimary,
              labelColor: cs.onPrimary,
              unselectedLabelColor: cs.onPrimary.withOpacity(0.7),
              labelStyle: text.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontFamily: 'CreatoDisplay',
              ),
              tabs: const [
                Tab(text: "Notifications"),
                Tab(text: "Support"),
              ],
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            BMUNotificationsTab(),
            BMUSupportTab(),
          ],
        ),
      ),
    );
  }
}
