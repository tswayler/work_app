// lib/modules/work_abroad/presentation/screens/work_abroad_faq_screen.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_easy_faq/flutter_easy_faq.dart';

class WorkAbroadFaqScreen extends StatelessWidget {
  const WorkAbroadFaqScreen({super.key});

  // Example FAQ data
  final List<Map<String, String>> faqData = const [
    {
      "question": "How do I apply for a job abroad?",
      "answer":
      "Browse jobs, open the job details page, and tap the Apply button. "
          "Make sure your profile is complete and required documents are uploaded.",
    },
    {
      "question": "How do I upload my CV?",
      "answer":
      "Go to the 'Upload Documents' section and select 'Upload CV'. "
          "Choose your CV from your device and submit.",
    },
    {
      "question": "Can I track my application status?",
      "answer":
      "Yes. Go to 'My Applications' in the Work Abroad section to track the status "
          "of each application (Pending, Shortlisted, Rejected, or Hired).",
    },
    {
      "question": "How do I report an issue?",
      "answer":
      "Navigate to 'Support' in the Work Abroad module to report an issue "
          "or contact our support team.",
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
          'Work Abroad FAQs',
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
          // 🔹 Top info cards
          _buildInfoCard(
            context: context,
            icon: LucideIcons.mail,
            title: 'Support Email',
            description: 'support@workabroad.com',
          ),
          const SizedBox(height: 10),
          _buildInfoCard(
            context: context,
            icon: LucideIcons.mapPin,
            title: 'Office Location',
            description: '123 Main Street, Accra, Ghana',
          ),
          const SizedBox(height: 10),
          _buildInfoCard(
            context: context,
            icon: LucideIcons.globe,
            title: 'Website',
            description: 'www.workabroad.com',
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

          // 🔹 FAQ items with EasyFaq
          ...faqData.map(
                (faq) => Padding(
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
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Reusable info card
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
