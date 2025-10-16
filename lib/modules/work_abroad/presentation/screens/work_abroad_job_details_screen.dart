import 'package:auto_size_text/auto_size_text.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/jobs/work_abroad_job_model.dart';
import '../../providers/work_abroad_jobs_provider.dart';
import '../widgets/job_apply_bottom_bar.dart';
import '../widgets/job_details_components.dart';

/// Displays job details.
/// - Tries: initialJob → cached jobs page → GET /api/jobs/{id}
class WorkAbroadJobDetailsScreen extends ConsumerWidget {
  final int jobId;
  final WorkAbroadJobModel? initialJob;

  const WorkAbroadJobDetailsScreen({
    super.key,
    required this.jobId,
    this.initialJob,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    // 1) Cached page
    final cached = ref.watch(workAbroadJobsProvider);
    // 2) Network fallback (details)
    final details = ref.watch(jobDetailProvider(jobId));

    WorkAbroadJobModel? pickFromCached() {
      return cached.maybeWhen(
        data: (res) => res.data.jobs.firstWhereOrNull((j) => j.id == jobId),
        orElse: () => null,
      );
    }

    // Prefer: initialJob → cached → details
    final jobFromCached = pickFromCached();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Job Details'),
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        elevation: 0,
      ),
      body: Builder(
        builder: (_) {
          // Render immediately from initial/cached while details load
          final immediate = initialJob ?? jobFromCached;
          if (immediate != null) {
            return _buildJobDetails(context, theme, immediate);
          }

          // Else, show the detail provider states
          return details.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Failed to load job details:\n$err',
                  textAlign: TextAlign.center,
                  style: tt.bodyLarge?.copyWith(color: cs.error),
                ),
              ),
            ),
            data: (resp) {
              final j = resp.data.jobs.firstWhereOrNull((e) => e.id == jobId);
              if (j == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Sorry, we couldn’t find that job.',
                      textAlign: TextAlign.center,
                      style: tt.bodyLarge?.copyWith(
                        color: tt.bodyLarge?.color?.withOpacity(0.6),
                      ),
                    ),
                  ),
                );
              }
              return _buildJobDetails(context, theme, j);
            },
          );
        },
      ),
    );
  }

  /// --- Main job details body ---
  Widget _buildJobDetails(BuildContext context, ThemeData theme, WorkAbroadJobModel job) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    final countryName   = (job.country?.name ?? '').trim();
    final continentName = (job.continent?.name ?? '').trim();
    final categoryName  = (job.category?.name ?? 'Uncategorized').trim();

    // Dates
    final createdAt  = _tryParse(job.createdAt);
    final approvedAt = _tryParse(job.approvedAt);
    final startDate  = _tryParse(job.startDate);
    final endDate    = _tryParse(job.endDate);

    // Published (best pick from available dates)
    final published = _bestOf([approvedAt, createdAt]);

    // Requirements
    final ageRange    = _rangeStr(job.minAge, job.maxAge);
    final heightRange = _rangeStr(job.minHeight, job.maxHeight, unit: 'm');
    final weightRange = _rangeStr(job.minWeight, job.maxWeight, unit: 'kg');
    final genders     = (job.specifiedGenders ?? '').trim();

    // Qualifications & program info
    final minQual  = (job.minQualification ?? '').trim();
    final maxQual  = (job.maxQualification ?? '').trim();
    final duration = (job.employmentDuration ?? '').trim();
    final benef    = job.noOfBeneficiaries;

    final sectionGap = const SizedBox(height: 16);

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          child: Column(
            children: [
              // --- Top meta card ---
              _buildCard(
                theme: theme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CompanyLogoSection(
                      companyName: categoryName,
                      logoUrl: '', // update if you have a logo url
                    ),
                    const SizedBox(height: 16),

                    // Title
                    Padding(
                      padding: const EdgeInsets.only(right: 4.0),
                      child: AutoSizeText(
                        job.name,
                        maxLines: 2,
                        minFontSize: 14,
                        maxFontSize: 22,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Location + basic meta
                    JobLocationAndMetaSection(
                      continent: continentName.isNotEmpty ? continentName : 'Unknown',
                      country: countryName.isNotEmpty ? countryName : 'Unknown',
                      category: categoryName,
                      published: published != null ? _relPast(published) : '—',
                    ),
                  ],
                ),
              ),
              sectionGap,

              // --- Requirements ---
              if (ageRange != null || heightRange != null || weightRange != null || genders.isNotEmpty)
                _buildCard(
                  theme: theme,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle('Requirements', theme: theme),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          if (ageRange != null)
                            _SpecChip(icon: Icons.cake, label: 'Age', value: ageRange),
                          if (heightRange != null)
                            _SpecChip(icon: Icons.height, label: 'Height', value: heightRange),
                          if (weightRange != null)
                            _SpecChip(icon: Icons.monitor_weight, label: 'Weight', value: weightRange),
                          if (genders.isNotEmpty)
                            _SpecChip(icon: Icons.wc, label: 'Genders', value: genders),
                        ],
                      ),
                    ],
                  ),
                ),
              if (ageRange != null || heightRange != null || weightRange != null || genders.isNotEmpty) sectionGap,

              // --- Qualifications ---
              if (minQual.isNotEmpty || maxQual.isNotEmpty)
                _buildCard(
                  theme: theme,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle('Qualifications', theme: theme),
                      const SizedBox(height: 12),
                      _KeyValuesGrid(items: [
                        if (minQual.isNotEmpty) _KV('Minimum', minQual),
                        if (maxQual.isNotEmpty) _KV('Maximum', maxQual),
                      ], theme: theme),
                    ],
                  ),
                ),
              if (minQual.isNotEmpty || maxQual.isNotEmpty) sectionGap,

              // --- Program Info ---
              if (duration.isNotEmpty || benef != null)
                _buildCard(
                  theme: theme,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle('Program Info', theme: theme),
                      const SizedBox(height: 12),
                      _KeyValuesGrid(items: [
                        if (duration.isNotEmpty) _KV('Employment duration', duration),
                        if (benef != null) _KV('Beneficiaries', '$benef'),
                      ], theme: theme),
                    ],
                  ),
                ),
              if (duration.isNotEmpty || benef != null) sectionGap,

              // --- Timeline ---
              _buildCard(
                theme: theme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle('Timeline', theme: theme),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      children: [
                        _IconKV(
                          icon: Icons.schedule,
                          title: 'Published',
                          value: published != null ? _relPast(published) : '—',
                          theme: theme,
                        ),
                        _IconKV(
                          icon: Icons.event_available,
                          title: 'Starts',
                          value: startDate != null ? _dateOnly(startDate) : '—',
                          theme: theme,
                        ),
                        _IconKV(
                          icon: Icons.event_busy,
                          title: 'Ends',
                          value: endDate != null ? _dateOnly(endDate) : '—',
                          theme: theme,
                        ),
                        _IconKV(
                          icon: Icons.access_time,
                          title: 'Expires',
                          value: endDate != null ? _relFuture(endDate) : '—',
                          theme: theme,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              sectionGap,

              // --- Summary / Description ---
              _buildCard(
                theme: theme,
                child: SummarySection(
                  summary: _plainText(job.description) ?? 'No summary provided',
                ),
              ),
            ],
          ),
        ),

        // Bottom apply bar
        Align(
          alignment: Alignment.bottomCenter,
          child: JobApplyBottomBar(
            jobId: job.id,  // keep as int if your widget expects int
            jobTitle: job.name,
            companyName: categoryName,
            location: [countryName, continentName]
                .where((e) => e.isNotEmpty)
                .join(', '),
            color: cs.primary,
          ),
        ),
      ],
    );
  }

  /// --- Card builder helper ---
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

  // ---------- Helpers (dates, ranges, text) ----------

  static DateTime? _tryParse(String? s) =>
      (s == null || s.isEmpty) ? null : DateTime.tryParse(s);

  static DateTime? _bestOf(List<DateTime?> candidates) =>
      candidates.firstWhereOrNull((d) => d != null);

  static String _dateOnly(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static String? _rangeStr<T>(T? min, T? max, {String? unit}) {
    final a = (min == null || '$min'.isEmpty) ? null : '$min';
    final b = (max == null || '$max'.isEmpty) ? null : '$max';
    if (a == null && b == null) return null;
    final base = (a ?? '') + (a != null && b != null ? ' - ' : '') + (b ?? '');
    return unit == null || unit.isEmpty ? base : '$base$unit';
  }

  String _relPast(DateTime d) {
    final now = DateTime.now();
    final diff = now.difference(d);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final w = (diff.inDays / 7).floor();
    return '$w week${w == 1 ? '' : 's'} ago';
  }

  String _relFuture(DateTime d) {
    final diff = d.difference(DateTime.now());
    final days = diff.inDays;
    if (days <= 0) return 'today';
    if (days == 1) return 'tomorrow';
    if (days < 7) return 'in $days days';
    final w = (days / 7).floor();
    return 'in $w week${w == 1 ? '' : 's'}';
  }

  /// --- Legacy helper kept for compatibility (not used directly) ---
  static DateTime _parseBestDate(WorkAbroadJobModel j) {
    DateTime? tryParse(String? s) =>
        (s == null || s.isEmpty) ? null : DateTime.tryParse(s);
    return tryParse(j.createdAt) ??
        tryParse(j.startDate) ??
        tryParse(j.approvedAt) ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  /// --- Build "25–45" range from min/max age (legacy compat) ---
  static String? _ageRange(WorkAbroadJobModel j) {
    final min = j.minAge;
    final max = j.maxAge;
    if (min == null && max == null) return null;
    if (min != null && max != null) return '$min–$max';
    return (min ?? max).toString();
  }

  /// --- Basic HTML → plain text ---
  static String? _plainText(String? html) {
    if (html == null || html.isEmpty) return null;
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .trim();
  }
}

/// ---------- Small UI bits for details ----------

class _SectionTitle extends StatelessWidget {
  final String text;
  final ThemeData theme;
  const _SectionTitle(this.text, {required this.theme});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
    );
  }
}

class _KV {
  final String k;
  final String v;
  _KV(this.k, this.v);
}

class _KeyValuesGrid extends StatelessWidget {
  final List<_KV> items;
  final ThemeData theme;
  const _KeyValuesGrid({required this.items, required this.theme});

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: items.map((e) {
        return ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(e.k, style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
              const SizedBox(height: 4),
              Text(e.v, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: cs.primary),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: tt.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: tt.labelSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _IconKV extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final ThemeData theme;

  const _IconKV({
    required this.icon,
    required this.title,
    required this.value,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: cs.primary),
          const SizedBox(width: 8),
          Text(
            '$title: ',
            style: tt.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: tt.labelSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
