// lib/modules/work_abroad/presentation/widgets/job_card.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import 'package:toastification/toastification.dart';
import '../../models/jobs/work_abroad_job_model.dart';
import '../../providers/work_abroad_saved_jobs_provider.dart';

class JobCard extends ConsumerWidget {
  final WorkAbroadJobModel job;
  final VoidCallback onTap;
  final bool isLoading;
  final String logoUrl;

  const JobCard({
    super.key,
    required this.job,
    required this.onTap,
    this.isLoading = false,
    this.logoUrl = '',
  });

  // Helpers
  String _relTime(DateTime? date) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inDays <= 0) return 'today';
    if (diff.inDays == 1) return 'yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final w = (diff.inDays / 7).floor();
    return '$w ${w == 1 ? 'week' : 'weeks'} ago';
  }

  String _relIn(DateTime? date) {
    if (date == null) return '';
    final diff = date.difference(DateTime.now());
    final days = diff.inDays;
    if (days <= 0) return 'today';
    if (days == 1) return 'tomorrow';
    if (days < 7) return 'in $days days';
    final w = (days / 7).floor();
    return 'in $w ${w == 1 ? 'week' : 'weeks'}';
  }

  DateTime? _parseDT(String? s) =>
      (s == null || s.isEmpty) ? null : DateTime.tryParse(s);

  String _rangeStr<T>(T? min, T? max, {String? unit}) {
    final a = (min == null || '$min'.isEmpty) ? null : '$min';
    final b = (max == null || '$max'.isEmpty) ? null : '$max';
    if (a == null && b == null) return '';
    final base = (a ?? '') + (a != null && b != null ? ' - ' : '') + (b ?? '');
    return unit == null || unit.isEmpty ? base : '$base$unit';
  }

  ImageProvider? _imageProviderOrNull(String url) {
    if (url.isEmpty) return null;
    if (url.startsWith('http')) return NetworkImage(url);
    return AssetImage(url);
  }

  bool _isOpen(DateTime? start, DateTime? end, int? isActive) {
    final now = DateTime.now();
    final activeFlag = (isActive ?? 0) == 1;
    final started = start == null || !now.isBefore(start);
    final notEnded = end == null || !now.isAfter(end);
    return activeFlag && started && notEnded;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final isSaved = ref.watch(isJobSavedProvider(job.id));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: isLoading
          ? _ShimmerJobCard(theme: theme)
          : _buildContent(context, theme, ref, isSaved),
    );
  }

  Widget _buildContent(
      BuildContext context,
      ThemeData theme,
      WidgetRef ref,
      bool isSaved,
      ) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    final createdAt = _parseDT(job.createdAt);
    final approvedAt = _parseDT(job.approvedAt);
    final startDate = _parseDT(job.startDate);
    final endDate = _parseDT(job.endDate);

    final open = _isOpen(startDate, endDate, job.isActive);
    final ageRange = _rangeStr(job.minAge, job.maxAge);
    final heightRange = _rangeStr(job.minHeight, job.maxHeight, unit: 'm');
    final weightRange = _rangeStr(job.minWeight, job.maxWeight, unit: 'kg');

    final publishedDate = approvedAt ?? createdAt;
    final publishedRel = _relTime(publishedDate);
    final expiresRel = _relIn(endDate);

    const lightGreenBg = Color(0xFFE6F6EA);
    const darkGreenText = Color(0xFF1B5E20);

    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- HEADER ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                CircleAvatar(
                  radius: 28,
                  backgroundColor: cs.surfaceContainerHighest,
                  backgroundImage: _imageProviderOrNull(logoUrl),
                  child: logoUrl.isEmpty
                      ? Icon(Icons.work_outline, color: cs.primary, size: 28)
                      : null,
                ),
                const SizedBox(width: 14),

                // Job title + category + new pill inline
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              job.name ?? '',
                              style: tt.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (open)
                            _StatusPill(
                              label: 'New',
                              color: lightGreenBg,
                              onColor: darkGreenText,
                              borderColor: Colors.transparent,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if ((job.category?.name ?? '').isNotEmpty)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.category, size: 14, color: cs.onSurfaceVariant),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                job.category!.name!,
                                style: tt.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                // Save button
                IconButton(
                  tooltip: isSaved ? 'Unsave job' : 'Save job',
                  icon: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: cs.primary,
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
                      title: Text(
                        nowSaved ? 'Saved to jobs' : 'Removed from saved jobs',
                      ),
                      autoCloseDuration: const Duration(seconds: 2),
                    );
                  },
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // ---------- RED REQUIREMENT CHIPS ----------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (ageRange.isNotEmpty)
                  _SpecChip(icon: Icons.cake, label: 'Age', value: ageRange),
                if (heightRange.isNotEmpty)
                  _SpecChip(icon: Icons.height, label: 'Height', value: heightRange),
                if (weightRange.isNotEmpty)
                  _SpecChip(icon: Icons.monitor_weight, label: 'Weight', value: weightRange),
              ],
            ),
          ),

          // ---------- CENTERED PUBLISHED & EXPIRES ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.schedule, size: 16, color: cs.primary),
                const SizedBox(width: 4),
                Text(
                  publishedRel.isNotEmpty ? 'Published $publishedRel' : 'Published —',
                  style: tt.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 20),
                Icon(Icons.access_time, size: 16, color: cs.primary),
                const SizedBox(width: 4),
                Text(
                  expiresRel.isNotEmpty ? 'Expires $expiresRel' : 'Expires —',
                  style: tt.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // ---------- CTA ----------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text(
                'View & Apply',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Flat red requirement chip
class _SpecChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _SpecChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    const redBg = Color(0xFFFFE5E5);
    const redText = Color(0xFFB71C1C);
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: redBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: redText),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: tt.labelSmall?.copyWith(
              color: redText,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: tt.labelSmall?.copyWith(
              color: redText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shimmer placeholder
class _ShimmerJobCard extends StatelessWidget {
  final ThemeData theme;
  const _ShimmerJobCard({required this.theme});

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;

    Widget box({double h = 14, double w = double.infinity, double r = 8}) =>
        Container(
          height: h,
          width: w,
          decoration: BoxDecoration(
            color: cs.surfaceVariant.withOpacity(0.55),
            borderRadius: BorderRadius.circular(r),
          ),
        );

    return Shimmer.fromColors(
      baseColor: cs.surfaceVariant.withOpacity(0.45),
      highlightColor: cs.surfaceVariant.withOpacity(0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                box(h: 56, w: 56, r: 28),
                const SizedBox(width: 14),
                Expanded(child: box(h: 18, r: 6)),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                box(h: 26, w: 110, r: 999),
                box(h: 26, w: 120, r: 999),
                box(h: 26, w: 120, r: 999),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: box(h: 14, w: 160),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: box(h: 48, r: 24),
          ),
        ],
      ),
    );
  }
}

/// Public skeleton for lists
class JobCardSkeleton extends StatelessWidget {
  const JobCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: _ShimmerJobCard(theme: theme),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color onColor;
  final Color? borderColor;
  const _StatusPill({
    required this.label,
    required this.color,
    required this.onColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: onColor, fontWeight: FontWeight.w700),
      ),
    );
  }
}
