import 'package:flutter/material.dart';
import 'package:sweetsheet/sweetsheet.dart';

/// SweetSheet for BMU: "Go to Dashboard" with Leave or Logout actions.
class BMULeaveOrLogoutSheet {
  static final SweetSheet _sheet = SweetSheet();

  static void show(
      BuildContext context, {
        required VoidCallback onLeave,                    // e.g. context.go('/modules')
        required Future<void> Function() onLogout,       // call BMU logout, then navigate
        bool dismissible = true,
      }) {
    _sheet.show(
      context: context,
      title: const Text('Go to Dashboard'),
      description: const Text(
        'Would you like to go to the dashboard while staying logged in, or log out first?',
      ),
      color: SweetSheetColor.DANGER, // Pick the vibe you want: NICE | WARNING | SUCCESS | DANGER
      icon: Icons.logout,
      isDismissible: dismissible,
      positive: SweetSheetAction(
        title: 'Go (Leave)',
        icon: Icons.open_in_new,
        onPressed: () {
          Navigator.of(context).pop(); // close the sheet
          onLeave();
        },
      ),
      negative: SweetSheetAction(
        title: 'LOG OUT',
        icon: Icons.logout,
        onPressed: () async {
          Navigator.of(context).pop(); // close the sheet first
          await onLogout();
        },
      ),
    );
  }
}
