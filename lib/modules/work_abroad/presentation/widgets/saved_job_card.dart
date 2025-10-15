// lib/modules/work_abroad/presentation/widgets/saved_job_card.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';

import '../../models/jobs/work_abroad_job_model.dart';
import '../../providers/work_abroad_saved_jobs_provider.dart'; // ✅ new saved jobs providers

class SavedJobCard extends ConsumerWidget {
  final WorkAbroadJobModel job;
  const SavedJobCard({super.key, required this.job});

  // ---------------- helpers ----------------
  DateTime? _dt(String? s) =>
      (s == null || s.isEmpty) ? null : DateTime.tryParse(s);

  String _relTime(DateTime? d) {
    if (d == null) return '';
    final diff = DateTime.now().difference(d);
    if (diff.inDays <= 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final w = (diff.inDays / 7).floor();
    return '$w ${w == 1 ? 'week' : 'weeks'} ago';
  }

  String _ageRange(num? a, num? b) {
    final hasA = a != null;
    final hasB = b != null;
    if (!hasA && !hasB) return '';
    if (hasA && hasB) return '${a!.toInt()}–${b!.toInt()}';
    return hasA ? '${a!.toInt()}+' : '≤${b!.toInt()}';
  }

  String _stripHtml(String? html) {
    if (html == null) return '';
    return html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .trim();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    // ✅ saved state
    final isSaved = ref.watch(isJobSavedProvider(job.id));

    final approvedAt = _dt(job.approvedAt);
    final createdAt = _dt(job.createdAt);
    final postedRel = _relTime(approvedAt ?? createdAt);

    final country = job.country?.name ?? '';
    final category = job.category?.name ?? '';
    final continent = job.continent?.name ?? '';
    final genders = job.specifiedGenders ?? '';

    final age = _ageRange(job.minAge, job.maxAge);
    final duration = job.employmentDuration ?? '';
    final summary = _stripHtml(job.description);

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
            // ---------- Header ----------
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: cs.surfaceContainerHighest,
                    child: Icon(Icons.work_outline, color: cs.primary, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title + job code / post type
                        Text(
                          job.name ?? '',
                          style: tt.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if ((job.jobCode ?? '').isNotEmpty)
                              Text(
                                '#${job.jobCode}',
                                style: tt.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            if ((job.postType ?? '').isNotEmpty)
                              Text(
                                '• ${job.postType}',
                                style: tt.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (postedRel.isNotEmpty)
                          Text(
                            'Posted $postedRel',
                            style: tt.bodySmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isSaved ? 'Unsave job' : 'Save job',
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_outline,
                      color: isSaved ? cs.primary : cs.outline,
                    ),
                    onPressed: () async {
                      await ref.read(toggleSavedJobProvider(job.id))();

                      final nowSaved = ref.read(isJobSavedProvider(job.id));
                      if (!context.mounted) return;
                      toastification.show(
                        context: context,
                        type: nowSaved
                            ? ToastificationType.success
                            : ToastificationType.info,
                        title: Text(nowSaved
                            ? 'Saved to jobs'
                            : 'Removed from saved jobs'),
                        autoCloseDuration: const Duration(seconds: 2),
                      );
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // ---------- Meta row ----------
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (country.isNotEmpty)
                    _MetaChip(icon: Icons.public, label: country),
                  if (continent.isNotEmpty)
                    _MetaChip(icon: Icons.travel_explore, label: continent),
                  if (category.isNotEmpty)
                    _MetaChip(icon: Icons.category, label: category),
                  if (genders.isNotEmpty)
                    _MetaChip(icon: Icons.wc, label: genders),
                  if (age.isNotEmpty)
                    _MetaChip(icon: Icons.cake, label: 'Age $age'),
                  if (duration.isNotEmpty)
                    _MetaChip(icon: Icons.schedule, label: duration),
                  if (job.noOfBeneficiaries != null)
                    _MetaChip(
                      icon: Icons.group,
                      label: '${job.noOfBeneficiaries} beneficiaries',
                    ),
                ],
              ),
            ),

            // ---------- Summary (stripped HTML) ----------
            if (summary.isNotEmpty)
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
                        summary.length > 160
                            ? '${summary.substring(0, 160)}…'
                            : summary,
                        style: tt.bodyMedium?.copyWith(height: 1.4),
                      ),
                    ),
                  ),
                ),
              ),

            // ---------- CTA ----------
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
      side: BorderSide(color: cs.outlineVariant.withOpacity(0.5)),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
