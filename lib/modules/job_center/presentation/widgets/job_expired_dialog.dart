import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart'; // Import Lottie for animations

void showExpiredDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Lottie Animation at the top
              Lottie.asset(
                'assets/animations/expired.json', // Path to your Lottie animation file
                height: 120,
                width: 120,
                fit: BoxFit.cover,
              ),
              const SizedBox(height: 16),

              // Title of the dialog
              const Text(
                "Oops! This Job Has Expired",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(height: 12),

              // Content of the dialog
              const Text(
                "Unfortunately, this job is no longer available because it has expired. Try browsing similar jobs or check back later for new opportunities!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 24),

              // "Browse More Jobs" Button
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Add navigation to a "Browse Jobs" screen or functionality here if needed
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
                  backgroundColor: Colors.teal.withOpacity(0.7), // Slightly transparent teal color
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30), // More rounded button
                  ),
                ),
                child: const Text(
                  "Browse More Jobs",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
