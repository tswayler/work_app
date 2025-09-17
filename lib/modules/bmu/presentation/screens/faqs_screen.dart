import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_easy_faq/flutter_easy_faq.dart';

class FAQsScreen extends StatelessWidget {
  const FAQsScreen({super.key});

  // FAQ data
  final List<Map<String, String>> faqData = const [
    {
      "question": "What is this app about?",
      "answer":
      "This app provides access to payment history, reports issues, and more.",
    },
    {
      "question": "How do I view my payment history?",
      "answer":
      "Navigate to 'Payment History' in the profile screen to view details.",
    },
    {
      "question": "How can I report an issue?",
      "answer":
      "You can report an issue by selecting 'Report an Issue' in the profile screen.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                cs.primary.withOpacity(0.9),
                cs.primary.withOpacity(0.7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text(
          'FAQs',
          style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      backgroundColor: cs.surface,
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Top info cards
          _buildInfoCard(
            context: context,
            icon: LucideIcons.facebook,
            title: 'Facebook',
            description: 'Follow us on Facebook for updates',
          ),
          const SizedBox(height: 10),
          _buildInfoCard(
            context: context,
            icon: LucideIcons.mapPin,
            title: 'Location',
            description: '1234 Street, City, Country',
          ),
          const SizedBox(height: 20),

          Text(
            'Frequently Asked Questions',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 16),

          // FAQ items with EasyFaq
          ...faqData.map((faq) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: EasyFaq(
              question: faq["question"]!,
              answer: faq["answer"]!,
              questionTextStyle: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
              anserTextStyle: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          )),
        ],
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
    final cs = theme.colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                cs.primary.withOpacity(0.08),
                cs.surface,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: cs.primary.withOpacity(0.15),
                radius: 24,
                child: Icon(icon, color: cs.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
