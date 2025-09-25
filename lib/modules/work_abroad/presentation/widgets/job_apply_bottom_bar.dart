import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

import '../../models/work_abroad_notifications.dart';
import '../../providers/applied_jobs_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/work_abroad_notifications_provider.dart';
import '../../providers/work_abroad_jobs_provider.dart';
import '../widgets/show_job_apply_confirmation_dialog.dart';

class JobApplyBottomBar extends ConsumerWidget {
  final String jobId;
  final String jobTitle;
  final String companyName;
  final String location;
  final Color color;

  const JobApplyBottomBar({
    super.key,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.color,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    final isLoggedIn = ref.watch(authProvider);
    final appliedJobsAsync = ref.watch(appliedJobsProvider);
    final hasApplied = appliedJobsAsync.asData?.value
        .any((a) => a.jobId == int.tryParse(jobId)) ??
        false;

    final asyncState = ref.watch(workAbroadJobsControllerProvider);
    final isSaved = asyncState.maybeWhen(
      data: (s) => s.savedIds.contains(int.tryParse(jobId) ?? -1),
      orElse: () => false,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // 🔹 Save Job Button
            IconButton(
              icon: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_outline,
                color: isSaved ? cs.primary : cs.onSurfaceVariant,
              ),
              onPressed: () async {
                final id = int.tryParse(jobId);
                if (id == null) return;

                await ref
                    .read(workAbroadJobsControllerProvider.notifier)
                    .toggleSaved(id);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isSaved
                          ? 'Removed from saved jobs'
                          : 'Saved to jobs',
                    ),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),

            // 🔹 Apply Button
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(LucideIcons.send),
                label: Text(
                  hasApplied ? 'Already Applied' : 'Apply',
                  style: tt.labelLarge?.copyWith(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: hasApplied ? Colors.grey : cs.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: hasApplied
                    ? null
                    : () async {
                  if (!isLoggedIn) {
                    context.go('/work-abroad/login');
                    return;
                  }

                  await showJobApplyConfirmationDialog(
                    context: context,
                    ref: ref,
                    jobId: jobId,
                    jobTitle: jobTitle,
                    companyName: companyName,
                    location: location,
                    onConfirmed: () {
                      // ✅ Build a WorkAbroadNotification object
                      final notification = WorkAbroadNotification(
                        title: "Application Submitted",
                        body: "You applied for $jobTitle at $companyName.",
                        type:
                        WorkAbroadNotificationType.jobApplication,
                        metadata: {
                          "jobId": jobId,
                        },
                      );

                      // ✅ Push Work Abroad notification
                      ref
                          .read(workAbroadNotificationsProvider.notifier)
                          .addNotification(notification);

                      // ✅ Navigate back with success flag
                      final encoded = Uri.encodeComponent(jobTitle);
                      context.go(
                          '/work-abroad/home?success=true&jobTitle=$encoded');
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
