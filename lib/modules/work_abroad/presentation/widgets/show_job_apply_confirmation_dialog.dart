// lib/modules/work_abroad/presentation/widgets/show_job_apply_confirmation_dialog.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:toastification/toastification.dart';

import '../../providers/work_abroad_applications_provider.dart';
import '../../providers/work_abroad_user_profile_provider.dart'; // waCurrentUserProvider
import 'job_apply_bottom_bar.dart' show ApplyException; // reuse exception type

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

  // Prefer cached user, fall back to fresh
  final cached = ref.read(waCurrentUserProvider).asData?.value;
  final user =
      cached ?? await ref.read(waCurrentUserProvider.future).catchError((_) => null);

  final fullName = user == null
      ? 'Not logged in'
      : '${(user.firstName ?? '').trim()} ${(user.lastName ?? '').trim()}'
      .trim();
  final registrationCode = user?.registrationCode ?? 'N/A';

  AwesomeDialog(
    context: context,
    dialogType: DialogType.noHeader,
    animType: AnimType.bottomSlide,
    dialogBackgroundColor: theme.cardColor,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Confirmation Required',
          style:
          tt.titleLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.bold),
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
          style: tt.bodySmall?.copyWith(
            color: tt.bodySmall?.color?.withOpacity(0.7),
          ),
        ),
      ],
    ),
    btnOk: TextButton.icon(
      onPressed: () async {
        Navigator.of(context).pop();

        final parsed = int.tryParse(jobId);
        if (parsed == null) {
          _showToast(
            context: context,
            type: ToastificationType.error,
            title: 'Invalid job id',
          );
          return;
        }

        try {
          // Optional: avoid duplicate applies
          final already = await ref
              .read(workAbroadApplicationsProvider.notifier)
              .hasApplied(parsed);

          if (already) {
            _showToast(
              context: context,
              type: ToastificationType.info,
              title: 'You already applied for "$jobTitle".',
            );
            return;
          }

          await ref.read(workAbroadApplicationsProvider.notifier).applyForJobById(
            jobId: parsed,
            jobTitle: jobTitle,
            companyName: companyName,
            location: location,
          );

          _showToast(
            context: context,
            type: ToastificationType.success,
            title: 'Application submitted',
            description: '"$jobTitle" • $companyName',
          );

          onConfirmed?.call();
        } on ApplyException catch (e) {
          final bullets =
          e.eligibilityErrors.isNotEmpty ? e.eligibilityErrors : _bulletsFrom(e.message);
          _showEligibilityToast(
            context: context,
            header: (e.statusCode == 400 || e.statusCode == 422)
                ? 'Not eligible'
                : 'Couldn’t apply',
            details: bullets.isNotEmpty ? bullets : [e.message],
            fullMessage: e.message,
          );
        } catch (e) {
          _showEligibilityToast(
            context: context,
            header: 'Unexpected error',
            details: [e.toString()],
            fullMessage: e.toString(),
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
      label: const Text(
        'No',
        style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
      ),
      style: TextButton.styleFrom(
        backgroundColor: theme.dividerColor.withOpacity(0.1),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
  ).show();
}

// ---------------------------------
// Toast helpers (toastification)
// ---------------------------------

void _showToast({
  required BuildContext context,
  required ToastificationType type,
  required String title,
  String? description,
}) {
  toastification.show(
    context: context,
    type: type,
    style: ToastificationStyle.fillColored,
    alignment: Alignment.topCenter,
    autoCloseDuration: const Duration(seconds: 3),
    showProgressBar: true,
    title: Text(title),
    description: description != null ? Text(description) : null,
  );
}

void _showEligibilityToast({
  required BuildContext context,
  required String header,
  required List<String> details,
  String? fullMessage,
}) {
  final List<Widget> messageWidgets = [
    ...details.map((e) => Text('• $e')).toList(),
    if (fullMessage != null && fullMessage.isNotEmpty) ...[
      const SizedBox(height: 8),
      Text(
        fullMessage,
        style: const TextStyle(fontSize: 13, height: 1.3),
      ),
    ],
  ];

  toastification.show(
    context: context,
    type: ToastificationType.error,
    style: ToastificationStyle.fillColored,
    alignment: Alignment.topCenter,
    autoCloseDuration: const Duration(seconds: 8),
    showProgressBar: true,
    title: Text(header),
    description: SizedBox(
      height: 160, // prevent overflows, scroll if long
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: messageWidgets,
        ),
      ),
    ),
  );
}

// Split the server message into bullet-ish items if no explicit list provided.
List<String> _bulletsFrom(String msg) {
  final parts = msg
      .split(RegExp(r'\. |\n|, and |;'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  // Strip common preamble like "You are not eligible because ..."
  return parts
      .where((p) => !p.toLowerCase().startsWith('you are not eligible'))
      .toList();
}
