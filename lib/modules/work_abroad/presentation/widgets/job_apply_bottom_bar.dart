import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

import '../../providers/applied_jobs_provider.dart';
import '../../providers/auth_provider.dart';
import '../widgets/show_job_apply_confirmation_dialog.dart'; // <-- new helper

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

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.bookmark_border),
              color: cs.primary,
              onPressed: () {
                // TODO: save job (optional)
              },
            ),
            const SizedBox(width: 8),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: hasApplied
                    ? null
                    : () async {
                  if (!isLoggedIn) {
                    context.push('/work-abroad/login');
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
                      final encoded = Uri.encodeComponent(jobTitle);
                      context.go('/work-abroad/home?success=true&jobTitle=$encoded');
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
