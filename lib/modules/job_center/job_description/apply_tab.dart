import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_state_notifier.dart';
import '../models/job_model.dart';
import '../presentation/screens/job_center_login_screen.dart';
import '../providers/saved_jobs_provider.dart';

void showAuthBottomSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const JobCenterLoginScreen(),
  );
}

class ApplyTab extends ConsumerWidget {
  final bool isSaved;
  final bool isApplying;
  final String jobId;
  final String jobTitle;
  final String companyName;
  final String location;
  final String category;
  final Function(BuildContext, WidgetRef, String) onApply;
  final Function(bool) onSave;

  const ApplyTab({
    super.key,
    required this.isSaved,
    required this.isApplying,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.category,
    required this.onApply,
    required this.onSave,
  });

  void _showToast(BuildContext context, bool isSavedNow) {
    final theme = Theme.of(context);
    final snackBar = SnackBar(
      content: Text(
        isSavedNow ? "Job saved" : "Job removed from saved",
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onInverseSurface,
        ),
      ),
      duration: const Duration(seconds: 2),
      backgroundColor: theme.colorScheme.inverseSurface,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authState = ref.watch(authStateProvider);
    final savedJobs = ref.watch(savedJobsProvider);

    final isJobSaved = savedJobs.any((job) => job.id.toString() == jobId);

    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Save Button
          IconButton(
            onPressed: () {
              final newState = !isJobSaved;
              ref.read(savedJobsProvider.notifier).toggleJob(
                Job(
                  id: jobId,
                  title: jobTitle,
                  companyName: companyName,
                  companyLogo: '',
                  location: location,
                  salary: 0.0,
                  type: 'Full Time',
                  highlights: const [],
                  jobDescription: '',
                  benefits: const [],
                  requirements: const [],
                  datePosted: DateTime.now(),
                  expirationDate: DateTime.now().add(const Duration(days: 30)),
                  requiredSkills: const [],
                  category: category,
                ),
              );
              _showToast(context, newState);
              onSave(newState);
            },
            icon: Icon(
              isJobSaved ? Icons.bookmark : LucideIcons.bookmark,
              color: isJobSaved ? colorScheme.primary : colorScheme.onSurfaceVariant,
              size: 28,
            ),
            tooltip: isJobSaved ? 'Unsave Job' : 'Save Job',
          ),
          const SizedBox(width: 10),

          // Apply Button
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                if (authState == AuthStatus.authenticated) {
                  // ✅ Use the NAMED route you registered: 'jobcenter-apply'
                  debugPrint('[ApplyTab] pushNamed jobcenter-apply -> $jobId');
                  context.pushNamed(
                    'jobcenter-apply',
                    pathParameters: {'jobId': jobId},
                  );

                  // If you prefer a raw path instead, make sure it's ABSOLUTE:
                  // context.push('/jobcenter/apply/$jobId');

                } else {
                  debugPrint('[ApplyTab] user is guest -> open login bottom sheet');
                  showAuthBottomSheet(context, ref);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                'Apply',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
