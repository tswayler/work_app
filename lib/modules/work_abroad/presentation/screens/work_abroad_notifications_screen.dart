import 'package:flutter/material.dart';
import '../widgets/work_abroad_notifications_tab.dart';
import '../widgets/work_abroad_support_tab.dart';

class WorkAbroadNotificationsScreen extends StatelessWidget {
  const WorkAbroadNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(160),
          child: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: colorScheme.primary,
            elevation: 0,
            flexibleSpace: Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 50),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back Button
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

                  // Title
                  Text(
                    "Work Abroad Inbox",
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cocogoose',
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            bottom: TabBar(
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withOpacity(0.6),
              labelStyle: textTheme.titleMedium?.copyWith(
                fontFamily: 'CreatoDisplay',
                fontWeight: FontWeight.bold,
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
            WorkAbroadNotificationsTab(),
            WorkAbroadSupportTab(),
          ],
        ),
      ),
    );
  }
}
