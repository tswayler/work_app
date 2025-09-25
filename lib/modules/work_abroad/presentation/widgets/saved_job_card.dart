// lib/modules/work_abroad/presentation/widgets/saved_job_card.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';

import '../../models/work_abroad_job_model.dart';
import '../../providers/work_abroad_jobs_provider.dart';

class SavedJobCard extends ConsumerWidget {
  final WorkAbroadJobModel job;
  const SavedJobCard({super.key, required this.job});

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
    final tt = theme.textTheme;

    final asyncState = ref.watch(workAbroadJobsControllerProvider);
    final isSaved = asyncState.maybeWhen(
      data: (s) => s.savedIds.contains(job.id),
      orElse: () => false,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Header row
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: cs.surfaceContainerHighest,
                    backgroundImage: job.logoUrl != null &&
                        job.logoUrl!.isNotEmpty &&
                        (job.logoUrl!.startsWith('http') ||
                            job.logoUrl!.startsWith('https'))
                        ? NetworkImage(job.logoUrl!)
                        : null,
                    child: (job.logoUrl == null || job.logoUrl!.isEmpty)
                        ? Icon(Icons.work_outline, color: cs.primary, size: 28)
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: tt.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          job.companyName,
                          style: tt.bodyMedium
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Posted ${getRelativeTime(job.postedDate)}',
                          style: tt.bodySmall
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_outline,
                      color: isSaved ? cs.primary : cs.outline,
                    ),
                    onPressed: () async {
                      await ref
                          .read(workAbroadJobsControllerProvider.notifier)
                          .toggleSaved(job.id);

                      toastification.show(
                        context: context,
                        type: isSaved
                            ? ToastificationType.info
                            : ToastificationType.success,
                        title: Text(
                          isSaved
                              ? 'Removed from saved jobs'
                              : 'Saved to jobs',
                        ),
                        autoCloseDuration: const Duration(seconds: 2),
                      );
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // 🔹 Meta row
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaChip(
                    icon: Icons.location_on_outlined,
                    label: [
                      job.country,
                      if ((job.region ?? '').isNotEmpty) job.region!
                    ].where((s) => s.trim().isNotEmpty).join(', '),
                  ),
                  _MetaChip(
                    icon: Icons.work_outline,
                    label: job.categoryName ?? job.categoryId.toString(),
                  ),
                  if (job.salary != null && job.salary!.isNotEmpty)
                    _MetaChip(icon: Icons.wallet, label: job.salary!),
                  if (job.ageRange != null && job.ageRange!.isNotEmpty)
                    _MetaChip(icon: Icons.person, label: job.ageRange!),
                ],
              ),
            ),

            // 🔹 Summary
            if (job.summary != null && job.summary!.isNotEmpty)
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
                        job.summary!.length > 140
                            ? '${job.summary!.substring(0, 140)}…'
                            : job.summary!,
                        style: tt.bodyMedium?.copyWith(height: 1.4),
                      ),
                    ),
                  ),
                ),
              ),

            // 🔹 CTA
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () {
                  context.push('/work-abroad/job/${job.id}', extra: job);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text(
                  'View Details',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
              ),
            ),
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
