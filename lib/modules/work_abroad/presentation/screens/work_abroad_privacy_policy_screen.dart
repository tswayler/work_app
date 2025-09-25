// lib/modules/work_abroad/presentation/screens/work_abroad_privacy_policy_screen.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class WorkAbroadPrivacyPolicyScreen extends StatelessWidget {
  const WorkAbroadPrivacyPolicyScreen({super.key});

  Widget _buildSection(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String body,
      }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.surfaceContainerHighest.withOpacity(0.6),
            cs.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.4)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 20, color: cs.primary),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: tt.bodyMedium?.copyWith(
                    color: cs.onSurface.withOpacity(0.8),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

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
          'Privacy Policy',
          style: tt.titleLarge?.copyWith(color: cs.onPrimary),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: cs.onPrimary),
        elevation: 0,
      ),
      backgroundColor: cs.surface,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Our Commitment to Your Privacy",
              style: tt.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "At Work Abroad, we respect your privacy and are committed to protecting "
                  "your personal data throughout your job search and application journey. "
                  "Below is how we handle and safeguard your information.",
              style: tt.bodyLarge?.copyWith(
                color: cs.onSurface.withOpacity(0.8),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Sections
            _buildSection(
              context,
              icon: LucideIcons.database,
              title: "Data Collection",
              body:
              "We collect the data you provide such as your name, CV, passport/ID, and work history. "
                  "We may also collect app usage statistics to improve your experience.",
            ),
            _buildSection(
              context,
              icon: LucideIcons.shieldCheck,
              title: "Data Protection",
              body:
              "Your data is securely stored and encrypted where applicable. "
                  "We implement strict measures to prevent unauthorized access, alteration, or misuse.",
            ),
            _buildSection(
              context,
              icon: LucideIcons.userCheck,
              title: "Your Rights",
              body:
              "You have full rights to access, update, or request deletion of your personal data. "
                  "You may also withdraw consent to data processing at any time.",
            ),
            _buildSection(
              context,
              icon: LucideIcons.share2,
              title: "Third-Party Sharing",
              body:
              "We do not share your data with external parties without your explicit consent. "
                  "If a job requires sharing specific details with an employer or embassy, "
                  "we will always request your approval first.",
            ),
            _buildSection(
              context,
              icon: LucideIcons.mail,
              title: "Contact Us",
              body:
              "If you have questions or concerns about this Privacy Policy, "
                  "please reach out to our support team at support@workabroad.com.",
            ),
          ],
        ),
      ),
    );
  }
}
