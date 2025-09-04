import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sweetsheet/sweetsheet.dart';

/// Reusable SweetSheet for "Leave or Log out" flows using GoRouter.
class LeaveOrLogoutSheet {
  static final SweetSheet _sheet = SweetSheet();

  /// Version where you pass explicit routes. Uses GoRouter under the hood.
  static void showWithRoutes(
      BuildContext context, {
        required String leaveTo,                 // e.g. '/modules'
        required Future<void> Function() onLogout,
        String? postLogoutTo,                   // default: leaveTo
        bool dismissible = true,
      }) {
    _sheet.show(
      context: context,
      title: const Text('Go to Dashboard'),
      description: const Text(
        'Would you like to go to the dashboard while staying logged in, or log out first?',
      ),
      color: SweetSheetColor.WARNING,
      icon: Icons.logout,
      isDismissible: dismissible,
      positive: SweetSheetAction(
        title: 'Go (Leave)',
        icon: Icons.open_in_new,
        onPressed: () {
          context.pop();        // ✅ close sheet
          context.go(leaveTo);  // ✅ GoRouter nav
        },
      ),
      negative: SweetSheetAction(
        title: 'LOG OUT',
        icon: Icons.logout,
        onPressed: () async {
          context.pop(); // close sheet first
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logging out...')),
          );
          await onLogout();
          if (context.mounted) {
            context.go(postLogoutTo ?? leaveTo);
          }
        },
      ),
    );
  }

  /// Callback version (still uses GoRouter to dismiss).
  static void show(
      BuildContext context, {
        required VoidCallback onLeave,
        required Future<void> Function() onLogout,
        bool dismissible = true,
      }) {
    _sheet.show(
      context: context,
      title: const Text('Go to Dashboard'),
      description: const Text(
        'Would you like to go to the dashboard while staying logged in, or log out first?',
      ),
      color: SweetSheetColor.NICE,
      icon: Icons.logout,
      isDismissible: dismissible,
      positive: SweetSheetAction(
        title: 'Go (Leave)',
        icon: Icons.open_in_new,
        onPressed: () {
          context.pop(); // ✅ close sheet via GoRouter
          onLeave();
        },
      ),
      negative: SweetSheetAction(
        title: 'LOG OUT',
        icon: Icons.logout,
        onPressed: () async {
          context.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logging out...')),
          );
          await onLogout();
        },
      ),
    );
  }
}
