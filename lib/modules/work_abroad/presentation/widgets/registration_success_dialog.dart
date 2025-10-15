import 'dart:async';
import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:go_router/go_router.dart';

/// Returns a Future that completes when the dialog is dismissed.
Future<void> showRegistrationSuccessDialog({
  required BuildContext context,
  required String code,
}) {
  final theme = Theme.of(context);
  final completer = Completer<void>();

  AwesomeDialog(
    context: context,
    dialogType: DialogType.success,
    animType: AnimType.bottomSlide,
    dialogBackgroundColor: theme.colorScheme.surface,
    dismissOnTouchOutside: false,
    dismissOnBackKeyPress: false,
    title: '🎉 Registration Successful',
    titleTextStyle: theme.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.bold,
      color: theme.colorScheme.primary,
    ),
    body: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Text('Your registration code is:', style: theme.textTheme.bodyLarge),
        const SizedBox(height: 8),
        Text(
          code,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          '📧 Please check your email for this code.\n'
              '🛡️ Keep it safe for future logins.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
    btnOkText: "Log In",
    btnOkColor: theme.colorScheme.primary,
    btnOkOnPress: () {
      // Navigate and complete the future
      context.go('/work-abroad/login');
      if (!completer.isCompleted) completer.complete();
    },
    // If the dialog is dismissed in any other way, complete too
    onDismissCallback: (type) {
      if (!completer.isCompleted) completer.complete();
    },
  ).show();

  return completer.future;
}
