import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
              "We respect your privacy and are committed to protecting your personal data. "
                  "Below is an outline of how we handle your information.",
              style: tt.bodyLarge?.copyWith(
                color: cs.onSurface.withOpacity(0.8),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),

            // Sections
            _buildSection(
              context,
              icon: LucideIcons.database,
              title: "Data Collection",
              body:
              "We collect data to improve your experience and provide personalized services. "
                  "This may include personal details, usage statistics, and device information.",
            ),
            _buildSection(
              context,
              icon: LucideIcons.shieldCheck,
              title: "Data Protection",
              body:
              "Your data is stored securely and we take measures to protect it against unauthorized access, alteration, or disclosure.",
            ),
            _buildSection(
              context,
              icon: LucideIcons.userCheck,
              title: "Your Rights",
              body:
              "You have the right to access, update, or request deletion of your personal data at any time.",
            ),
            _buildSection(
              context,
              icon: LucideIcons.mail,
              title: "Contact Us",
              body:
              "If you have any concerns or questions about this policy, please reach out to our support team.",
            ),
          ],
        ),
      ),
    );
  }
}
