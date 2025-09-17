import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ⬇️ Use the local-session user provider (reads wa_user from SharedPreferences)
import '../../providers/work_abroad_user_profile_provider.dart';

class UploadPassportScreen extends ConsumerWidget {
  const UploadPassportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final userAsync = ref.watch(waCurrentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Passport Details'),
        leading: const BackButton(),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Text(
            '❌ Failed to load passport details: $err',
            style: textTheme.bodyMedium?.copyWith(color: cs.error),
          ),
        ),
        data: (user) {
          if (user == null) {
            return Center(
              child: Text(
                '⚠️ No user logged in',
                style: textTheme.titleSmall?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            );
          }

          // ✅ Safely handle passport fields
          final passportNumber = (user.passportNumber?.trim().isNotEmpty ?? false)
              ? user.passportNumber!.trim()
              : 'Not Provided';

          String expiryDate = 'Not Provided';
          final rawExpiry = user.passportExpiry?.trim();
          if (rawExpiry != null && rawExpiry.isNotEmpty) {
            final parsed = DateTime.tryParse(rawExpiry);
            if (parsed != null) {
              expiryDate =
              '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
            } else {
              expiryDate = rawExpiry; // fallback to raw string if parse fails
            }
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              elevation: 0,
              color: cs.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: cs.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Passport Information',
                      style: textTheme.titleLarge?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: cs.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildReadOnlyField(
                      context,
                      label: 'Passport Number',
                      value: passportNumber,
                    ),
                    const SizedBox(height: 16),
                    _buildReadOnlyField(
                      context,
                      label: 'Expiry Date',
                      value: expiryDate,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// ✅ Helper widget for read-only display fields (theme-driven)
  Widget _buildReadOnlyField(
      BuildContext context, {
        required String label,
        required String value,
      }) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withOpacity(0.35),
            border: Border.all(color: cs.outlineVariant),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: cs.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
