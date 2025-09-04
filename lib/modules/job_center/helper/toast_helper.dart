import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ToastHelper {
  static Future<void> showWelcomeToast(BuildContext context, String name) async {
    // Retrieve SharedPreferences instance
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Check if the welcome toast has already been shown
    bool hasShownWelcomeToast = prefs.getBool('hasShownWelcomeToast') ?? false;

    if (hasShownWelcomeToast) {
      return;  // Don't show the toast if it's already been shown
    }

    // Show the toast
    toastification.show(
      context: context,
      title: const Text("Welcome!"),
      description: Text("Welcome, $name! 👋 Let's explore your job recommendations."),
      type: ToastificationType.success,
      style: ToastificationStyle.flatColored,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 6),
      icon: const Icon(Icons.work, color: Colors.black54),
    );

    // Update SharedPreferences to mark that the welcome toast has been shown
    await prefs.setBool('hasShownWelcomeToast', true);
  }

  static void showErrorToast(BuildContext context, String message) {
    toastification.show(
      context: context,
      title: const Text("Oops!"),
      description: Text(message),
      type: ToastificationType.error,
      style: ToastificationStyle.fillColored,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 5),
      icon: const Icon(Icons.error, color: Colors.redAccent),
    );
  }

  static void showSuccessToast(BuildContext context, String message) {
    toastification.show(
      context: context,
      title: const Text("Success!"),
      description: Text(message),
      type: ToastificationType.success,
      style: ToastificationStyle.flatColored,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 4),
      icon: const Icon(Icons.check_circle, color: Colors.green),
    );
  }
}
