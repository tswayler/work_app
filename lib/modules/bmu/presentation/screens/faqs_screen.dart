import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:lucide_icons/lucide_icons.dart';

class FAQsScreen extends StatelessWidget {
  const FAQsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary, // Red in light mode, adjusted in dark
        title: Text(
          'FAQs',
          style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        color: theme.scaffoldBackgroundColor, // Cream in light mode
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Top two info cards
            _buildInfoCard(
              context: context,
              icon: LucideIcons.facebook,
              title: 'Facebook',
              description: 'Follow us on Facebook for updates',
            ),
            const SizedBox(height: 8),
            _buildInfoCard(
              context: context,
              icon: LucideIcons.mapPin,
              title: 'Location',
              description: '1234 Street, City, Country',
            ),
            const SizedBox(height: 16),

            Text(
              'Frequently Asked Questions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // FAQ items
            _buildFAQItem(
              context: context,
              question: 'What is this app about?',
              answer: 'This app provides access to payment history, reports issues, and more.',
            ),
            _buildFAQItem(
              context: context,
              question: 'How do I view my payment history?',
              answer: 'Navigate to "Payment History" in the profile screen to view details.',
            ),
            _buildFAQItem(
              context: context,
              question: 'How can I report an issue?',
              answer: 'You can report an issue by selecting "Report an Issue" in the profile screen.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem({
    required BuildContext context,
    required String question,
    required String answer,
  }) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: GFAccordion(
        title: question,
        titleBorder: Border.all(color: Colors.transparent),
        textStyle: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold),
        contentChild: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            answer,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
          ),
        ),
        collapsedIcon: Icon(Icons.keyboard_arrow_down, color: theme.colorScheme.primary),
        expandedIcon: Icon(Icons.keyboard_arrow_up, color: theme.colorScheme.primary),
        contentBackgroundColor: theme.colorScheme.surfaceContainerHighest,
      ),
    );
  }
}
