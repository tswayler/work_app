import 'package:flutter/material.dart';
import '../notification/notifications_tab.dart';
import '../presentation/widgets/custom_app_bar.dart';


class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'Notifications',
          showBackButton: true,
          bottom: TabBar(
            tabs: [
              Tab(text: 'Notifications'),
              Tab(text: 'Support'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            NotificationsTab(),
            Center(child: Text('Support tab coming soon')),
          ],
        ),
      ),
    );
  }
}