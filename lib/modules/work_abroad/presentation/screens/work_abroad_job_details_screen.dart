import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';

import '../../models/work_abroad_job_model.dart';
import '../../providers/work_abroad_jobs_provider.dart';
import '../widgets/job_details_components.dart';
import '../widgets/job_apply_bottom_bar.dart';

class WorkAbroadJobDetailsScreen extends ConsumerWidget {
  final String jobId;

  const WorkAbroadJobDetailsScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // ✅ Synchronous list now
    final List<WorkAbroadJobModel> jobs = ref.watch(workAbroadJobsProvider);

    // Find the job
    final WorkAbroadJobModel? job =
    jobs.firstWhereOrNull((j) => j.id.toString() == jobId);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Job Details'),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
      ),

      body: job == null
          ? Center(
        child: Text(
          'Sorry, we couldn’t find that job.',
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: textTheme.bodyLarge?.color?.withOpacity(0.6),
          ),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildCard(
              theme: theme,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CompanyLogoSection(
                    companyName: job.companyName,
                    logoUrl: job.logoUrl ?? '',
                  ),
                  const SizedBox(height: 16),
                  JobTitleSection(title: job.title),
                  const SizedBox(height: 12),
                  JobLocationAndMetaSection(
                    continent: job.continentName ?? 'Unknown',
                    country: job.country,
                    category: job.categoryName ?? 'Uncategorized',
                    published: _formatRelativeDate(job.postedDate),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildCard(
              theme: theme,
              child: EligibilitySection(
                ageRange: job.ageRange ?? 'Not specified',
              ),
            ),
            const SizedBox(height: 16),
            _buildCard(
              theme: theme,
              child: SummarySection(
                summary: job.summary ?? 'No summary provided',
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),

      // ✅ Bottom apply bar only when job exists
      bottomNavigationBar: job == null
          ? const SizedBox.shrink()
          : JobApplyBottomBar(
        jobId: job.id.toString(),
        jobTitle: job.title,
        companyName: job.companyName,
        location: "${job.country}, ${job.region ?? ''}",
        color: colorScheme.primary,
      ),
    );
  }

  /// ✅ Card Builder
  Widget _buildCard({required Widget child, required ThemeData theme}) {
    return Card(
      elevation: 0,
      color: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor, width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }

  /// ✅ Format posted date nicely
  String _formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${(diff.inDays / 7).floor()} weeks ago';
  }
}
