// lib/modules/work_abroad/presentation/widgets/job_card.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import 'package:toastification/toastification.dart';
import '../../models/jobs/work_abroad_job_model.dart';
import '../../providers/work_abroad_saved_jobs_provider.dart';

class JobCard extends ConsumerWidget {
  final WorkAbroadJobModel job;     // ✅ use your model directly
  final VoidCallback onTap;         // open details
  final bool isLoading;
  final String logoUrl;

  const JobCard({
    super.key,
    required this.job,
    required this.onTap,
    this.isLoading = false,
    this.logoUrl = '',
  });

  // ------------ helpers ------------
  String _relTime(DateTime? date) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inDays <= 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final w = (diff.inDays / 7).floor();
    return '$w ${w == 1 ? 'week' : 'weeks'} ago';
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

  String _stripHtml(String? html) {
    if (html == null) return '';
    return html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .trim();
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

    final heightRange = _rangeStr(job.minHeight, job.maxHeight, unit: 'm');
    final weightRange = _rangeStr(job.minWeight, job.maxWeight, unit: 'kg');
    final ageRange = _rangeStr(job.minAge, job.maxAge);
    final postedRel = _relTime(approvedAt ?? createdAt);

    final country = job.country?.name ?? '';
    final category = job.category?.name ?? '';
    final continent = job.continent?.name ?? '';
    final desc = _stripHtml(job.description);

    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- Header ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: cs.surfaceContainerHighest,
                  backgroundImage: _imageProviderOrNull(logoUrl),
                  child: logoUrl.isEmpty
                      ? Icon(Icons.work_outline, color: cs.primary, size: 28)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title + status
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
                          _StatusPill(
                            label: open ? 'Open' : 'Closed',
                            color: open ? cs.primary : cs.error,
                            onColor:
                            open ? cs.onPrimary : cs.onErrorContainer,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Code + post type
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            job.jobCode != null ? '#${job.jobCode}' : '',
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
                      Text(
                        postedRel.isNotEmpty ? 'Posted $postedRel' : '',
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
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
                          nowSaved ? 'Saved to jobs' : 'Removed from saved jobs'),
                      autoCloseDuration: const Duration(seconds: 2),
                    );
                  },
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // ---------- Meta Chips ----------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (country.isNotEmpty) _MetaChip(icon: Icons.public, label: country),
                if (continent.isNotEmpty)
                  _MetaChip(icon: Icons.travel_explore, label: continent),
                if (category.isNotEmpty)
                  _MetaChip(icon: Icons.category, label: category),
                if ((job.specifiedGenders ?? '').isNotEmpty)
                  _MetaChip(icon: Icons.wc, label: job.specifiedGenders!),
                if (ageRange.isNotEmpty)
                  _MetaChip(icon: Icons.cake, label: 'Age $ageRange'),
                if ((job.employmentDuration ?? '').isNotEmpty)
                  _MetaChip(icon: Icons.schedule, label: job.employmentDuration!),
                if (job.noOfBeneficiaries != null)
                  _MetaChip(
                      icon: Icons.group,
                      label: '${job.noOfBeneficiaries} beneficiaries'),
                if (heightRange.isNotEmpty)
                  _MetaChip(icon: Icons.height, label: 'H: $heightRange'),
                if (weightRange.isNotEmpty)
                  _MetaChip(icon: Icons.monitor_weight, label: 'W: $weightRange'),
                if ((job.minQualification ?? '').isNotEmpty)
                  _MetaChip(
                      icon: Icons.school, label: 'Min: ${job.minQualification}'),
                if ((job.maxQualification ?? '').isNotEmpty)
                  _MetaChip(
                      icon: Icons.school, label: 'Max: ${job.maxQualification}'),
              ],
            ),
          ),

          // ---------- Dates Row ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: _KeyValue(
                    title: 'Start',
                    value: startDate != null
                        ? _dateOnly(startDate)
                        : '—',
                  ),
                ),
                Expanded(
                  child: _KeyValue(
                    title: 'End',
                    value: endDate != null ? _dateOnly(endDate) : '—',
                  ),
                ),
                Expanded(
                  child: _KeyValue(
                    title: 'Approved',
                    value: approvedAt != null ? _dateOnly(approvedAt) : '—',
                    alignEnd: true,
                  ),
                ),
              ],
            ),
          ),

          // ---------- Description (stripped HTML) ----------
          if (desc.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    color: theme.colorScheme.surface.withOpacity(0.6),
                    child: Text(
                      desc.length > 220 ? '${desc.substring(0, 220)}…' : desc,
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

  String _dateOnly(DateTime? d) {
    if (d == null) return '—';
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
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
            Container(height: 20, width: 220, color: cs.surface),
            const SizedBox(height: 12),
            Container(height: 14, width: 140, color: cs.surface),
            const SizedBox(height: 20),
            Container(height: 100, width: double.infinity, color: cs.surface),
            const SizedBox(height: 20),
            Container(height: 40, width: 160, color: cs.surface),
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

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color onColor;
  const _StatusPill({
    required this.label,
    required this.color,
    required this.onColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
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

class _KeyValue extends StatelessWidget {
  final String title;
  final String value;
  final bool alignEnd;
  const _KeyValue({
    required this.title,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment:
      alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
