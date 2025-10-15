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
          // If we can render immediately from initial/cached, do so while details load in background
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

    final countryName = (job.country?.name ?? '').trim();
    final continentName = (job.continent?.name ?? '').trim();
    final categoryName = (job.category?.name ?? 'Uncategorized').trim();

    // "Posted" date derived from available timestamps
    final posted = _parseBestDate(job);

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          child: Column(
            children: [
              _buildCard(
                theme: theme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CompanyLogoSection(
                      companyName: categoryName,
                      logoUrl: '', // no logo yet
                    ),
                    const SizedBox(height: 16),

                    // Title: use AutoSizeText to avoid overflow
                    Padding(
                      padding: const EdgeInsets.only(right: 4.0),
                      child: AutoSizeText(
                        job.name,
                        maxLines: 2,
                        minFontSize: 14,
                        maxFontSize: 22,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Meta section: keep flexible to prevent RenderFlex overflow
                    JobLocationAndMetaSection(
                      continent: continentName.isNotEmpty ? continentName : 'Unknown',
                      country: countryName.isNotEmpty ? countryName : 'Unknown',
                      category: categoryName,
                      published: _formatRelativeDate(posted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _buildCard(
                theme: theme,
                child: EligibilitySection(
                  ageRange: _ageRange(job) ?? 'Not specified',
                ),
              ),
              const SizedBox(height: 16),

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
            jobId: job.id,  // 👈 Convert to String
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

  /// --- Format posted date nicely ---
  String _formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final weeks = (diff.inDays / 7).floor();
    return '$weeks week${weeks == 1 ? '' : 's'} ago';
  }

  /// --- Parse best-effort “posted” date ---
  static DateTime _parseBestDate(WorkAbroadJobModel j) {
    DateTime? tryParse(String? s) =>
        (s == null || s.isEmpty) ? null : DateTime.tryParse(s);
    return tryParse(j.createdAt) ??
        tryParse(j.startDate) ??
        tryParse(j.approvedAt) ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  /// --- Build "25–45" range from min/max age ---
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
