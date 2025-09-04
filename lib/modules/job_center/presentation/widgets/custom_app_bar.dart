// 📁 lib/widgets/custom_app_bar.dart

import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: showBackButton
          ? IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      )
          : null,
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Cocogoose',
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(bottom == null ? kToolbarHeight : kToolbarHeight + bottom!.preferredSize.height);
}

// 🔁 Example of triggering a notification when applying to a job (e.g., in appliedJobsProvider):

// Inside your addApplication method or wherever appropriate
// ref.read(notificationProvider.notifier).addNotification(
//   AppNotification(
//     id: UniqueKey().toString(),
//     title: 'Job Application Submitted',
//     body: 'You applied to ${application.title} at ${application.company}',
//     timestamp: DateTime.now(),
//   ),
// );
