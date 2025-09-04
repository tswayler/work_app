import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:awesome_dialog/awesome_dialog.dart';

import '../../providers/applied_jobs_provider.dart';
import '../../providers/work_abroad_user_profile_provider.dart'; // waCurrentUserProvider

Future<void> showJobApplyConfirmationDialog({
  required BuildContext context,
  required WidgetRef ref,
  required String jobId,
  required String jobTitle,
  required String companyName,
  required String location,
  VoidCallback? onConfirmed,
}) async {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final tt = theme.textTheme;

  // Prefer cached, else await
  final cached = ref.read(waCurrentUserProvider).asData?.value;
  final user = cached ?? await ref.read(waCurrentUserProvider.future).catchError((_) => null);

  final fullName = user == null
      ? 'Not logged in'
      : '${user.firstName.trim()} ${user.lastName.trim()}'.trim();
  final registrationCode = user?.registrationCode ?? 'N/A';

  AwesomeDialog(
    context: context,
    dialogType: DialogType.noHeader,
    animType: AnimType.bottomSlide,
    dialogBackgroundColor: theme.cardColor,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Confirmation Required',
          style: tt.titleLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        CircleAvatar(
          radius: 36,
          backgroundColor: cs.primary.withOpacity(0.2),
          child: Icon(Icons.person, size: 36, color: cs.primary),
        ),
        const SizedBox(height: 12),
        Text(fullName, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(
          'Registration Code: $registrationCode',
          style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Text(
          'Do you want to apply for this job?',
          textAlign: TextAlign.center,
          style: tt.bodyMedium,
        ),
        const SizedBox(height: 10),
        Text(
          jobTitle,
          textAlign: TextAlign.center,
          style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          '$companyName • $location',
          textAlign: TextAlign.center,
          style: tt.bodySmall?.copyWith(color: tt.bodySmall?.color?.withOpacity(0.7)),
        ),
      ],
    ),
    btnOk: TextButton.icon(
      onPressed: () async {
        Navigator.of(context).pop();
        final parsed = int.tryParse(jobId);
        if (parsed == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invalid job id.')),
          );
          return;
        }

        try {
          // Optional: prevent duplicate apply taps
          final already = await ref.read(appliedJobsProvider.notifier).hasApplied(parsed);
          if (already) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('You already applied for "$jobTitle".')),
            );
            return;
          }

          await ref.read(appliedJobsProvider.notifier).applyForJobById(
            jobId: parsed,
            jobTitle: jobTitle,
            companyName: companyName,
            location: location,
          );

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Applied to "$jobTitle"')),
          );
          onConfirmed?.call();
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Failed to apply: $e')),
          );
        }
      },
      icon: const Icon(Icons.check_circle, color: Colors.white),
      label: const Text('Yes', style: TextStyle(color: Colors.white)),
      style: TextButton.styleFrom(
        backgroundColor: cs.primary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    btnCancel: TextButton.icon(
      onPressed: () => Navigator.of(context).pop(),
      icon: const Icon(Icons.cancel, color: Colors.black87),
      label: const Text('No', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
      style: TextButton.styleFrom(
        backgroundColor: theme.dividerColor.withOpacity(0.1),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
  ).show();
}
