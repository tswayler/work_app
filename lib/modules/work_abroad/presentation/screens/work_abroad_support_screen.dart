// lib/modules/work_abroad/presentation/screens/work_abroad_support_screen.dart
import 'package:flutter/material.dart';

class WorkAbroadSupportScreen extends StatelessWidget {
  const WorkAbroadSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Support & Report Issue")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text("Need Help?", style: tt.headlineSmall),
            const SizedBox(height: 16),
            Text(
              "If you encounter any issues or need support, you can reach us below.",
              style: tt.bodyMedium,
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text("support@workabroad.com"),
              subtitle: const Text("Send us an email"),
              onTap: () {
                // Later: launch mailto:
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: const Text("+233 123 456 789"),
              subtitle: const Text("Call our support team"),
              onTap: () {
                // Later: launch phone dialer
              },
            ),
          ],
        ),
      ),
    );
  }
}
