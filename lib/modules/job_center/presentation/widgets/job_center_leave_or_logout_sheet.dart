import 'package:flutter/material.dart';
import 'package:sweetsheet/sweetsheet.dart';

class LeaveOrLogoutSheet {
  static final SweetSheet _sheet = SweetSheet();

  static void show(
      BuildContext context, {
        required VoidCallback onLeave,                    // e.g. context.go('/modules')
        required Future<void> Function() onLogout,       // call your logout, then navigate
        bool dismissible = true,
      }) {
    _sheet.show(
      context: context,
      title: const Text('Go to Dashboard'),
      description: const Text(
        'Would you like to go to the dashboard while staying logged in, or log out first?',
      ),
      color: SweetSheetColor.SUCCESS,
      icon: Icons.logout,
      isDismissible: dismissible,
      positive: SweetSheetAction(
        title: 'Go (Leave)',
        icon: Icons.open_in_new,
        onPressed: () {
          Navigator.of(context).pop();
          onLeave();
        },
      ),
      negative: SweetSheetAction(
        title: 'LOG OUT',
        icon: Icons.logout,
        onPressed: () async {
          Navigator.of(context).pop();
          await onLogout();
        },
      ),
    );
  }
}
