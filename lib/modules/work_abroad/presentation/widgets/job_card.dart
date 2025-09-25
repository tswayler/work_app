import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import 'package:toastification/toastification.dart';

import '../../providers/work_abroad_jobs_provider.dart';

class JobCard extends ConsumerWidget {
  final int jobId;
  final String jobTitle;
  final String companyName;
  final String location;
  final String salary;
  final String category;
  final String ageRange;
  final String summary;
  final DateTime datePosted;
  final DateTime expirationDate;
  final VoidCallback onTap;
  final bool isLoading;
  final String logoUrl;

  const JobCard({
    super.key,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.salary,
    required this.category,
    required this.ageRange,
    required this.summary,
    required this.datePosted,
    required this.expirationDate,
    required this.onTap,
    this.isLoading = false,
    required this.logoUrl,
  });

  String getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${(diff.inDays / 7).floor()} weeks ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final asyncState = ref.watch(workAbroadJobsControllerProvider);
    final isSaved = asyncState.maybeWhen(
      data: (s) => s.savedIds.contains(jobId),
      orElse: () => false,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: isLoading
            ? _buildLoadingPlaceholder(theme)
            : _buildContent(context, theme, ref, isSaved),
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, ThemeData theme, WidgetRef ref, bool isSaved) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with logo + job info
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: cs.surfaceContainerHighest,
                backgroundImage: logoUrl.isNotEmpty
                    ? (logoUrl.startsWith('http') || logoUrl.startsWith('https')
                    ? NetworkImage(logoUrl) as ImageProvider
                    : AssetImage(logoUrl))
                    : null,
                child: logoUrl.isEmpty
                    ? Icon(Icons.work_outline, color: cs.primary, size: 28)
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jobTitle,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      companyName,
                      style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Posted ${getRelativeTime(datePosted)}',
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: cs.primary,
                ),
                onPressed: () {
                  ref
                      .read(workAbroadJobsControllerProvider.notifier)
                      .toggleSaved(jobId);

                  toastification.show(
                    context: context,
                    type: isSaved
                        ? ToastificationType.info
                        : ToastificationType.success,
                    title: Text(isSaved
                        ? 'Removed from saved jobs'
                        : 'Saved to jobs'),
                    autoCloseDuration: const Duration(seconds: 2),
                  );
                },
              )
            ],
          ),
        ),

        const Divider(height: 1),

        // Metadata row with chips
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetaChip(icon: Icons.place, label: location),
              _MetaChip(icon: Icons.category, label: category),
              _MetaChip(icon: Icons.attach_money, label: '₵$salary'),
              _MetaChip(icon: Icons.accessibility_new, label: ageRange),
            ],
          ),
        ),

        // Summary with frosted glass effect
        Padding(
          padding: const EdgeInsets.all(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                color: cs.surface.withOpacity(0.6),
                child: Text(
                  summary.length > 140
                      ? '${summary.substring(0, 140)}…'
                      : summary,
                  style: tt.bodyMedium?.copyWith(height: 1.4),
                ),
              ),
            ),
          ),
        ),

        // CTA button at the bottom
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text(
              'Apply Now',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingPlaceholder(ThemeData theme) {
    final cs = theme.colorScheme;
    return Shimmer.fromColors(
      baseColor: cs.outlineVariant.withOpacity(0.3),
      highlightColor: cs.outlineVariant.withOpacity(0.15),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(height: 20, width: 200, color: cs.surface),
            const SizedBox(height: 12),
            Container(height: 14, width: 120, color: cs.surface),
            const SizedBox(height: 20),
            Container(height: 100, width: double.infinity, color: cs.surface),
            const SizedBox(height: 20),
            Container(height: 40, width: 140, color: cs.surface),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(icon, size: 16, color: cs.primary),
      label: Text(label, overflow: TextOverflow.ellipsis),
      backgroundColor: cs.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
