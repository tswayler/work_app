import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../providers/work_abroad_jobs_provider.dart';
import '../widgets/job_card.dart';

class JobsByContinentScreen extends ConsumerWidget {
  final int continentId;
  final String continentName;

  const JobsByContinentScreen({
    super.key,
    required this.continentId,
    required this.continentName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Now returns a List<WorkAbroadJobModel>, not AsyncValue
    final jobs = ref.watch(jobsByContinentProvider(continentId));

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      // Light mode will be pure white if you applied our theme update
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildHeader(continentName, tt, cs, isDark),

          if (jobs.isEmpty)
            _buildEmptyState(tt, cs)
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList.separated(
                itemCount: jobs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final job = jobs[index];
                  return JobCard(
                    jobId: job.id.toString(),
                    jobTitle: job.title,
                    companyName: job.companyName,
                    location: [
                      job.country,
                      if ((job.region ?? '').isNotEmpty) job.region!
                    ].where((s) => s != null && s!.trim().isNotEmpty).join(', '),
                    salary: job.salary ?? 'Salary not specified',
                    category: job.categoryName ?? job.categoryId.toString(),
                    ageRange: job.ageRange ?? 'N/A',
                    summary: job.summary ?? 'No summary provided',
                    datePosted: job.postedDate,
                    expirationDate: job.expirationDate,
                    logoUrl: job.logoUrl ?? '',
                    isSaved: false,
                    isLoading: false,
                    onSave: () {
                      // TODO: integrate with saved state if needed
                    },
                    onTap: () => context.push('/work-abroad/job/${job.id}'),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  /// Header with theme-aware gradient and legible foreground.
  SliverAppBar _buildHeader(
      String continent,
      TextTheme tt,
      ColorScheme cs,
      bool isDark,
      ) {
    // Use a richer/darker blend in dark mode, brand gradient in light mode
    final gradient = isDark
        ? LinearGradient(
      colors: [
        const Color(0xFF0D2A52), // deep navy for dark headers
        cs.surface,               // blend into dark surface
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    )
        : LinearGradient(
      colors: [
        cs.primary.withOpacity(0.20),
        cs.primary,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final bgColor = isDark ? const Color(0xFF0D2A52) : cs.primary;
    final fgColor = isDark ? Colors.white : cs.onPrimary;

    return SliverAppBar(
      backgroundColor: bgColor,
      foregroundColor: fgColor,
      pinned: true,
      expandedHeight: 220,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(gradient: gradient),
          child: SafeArea(
            bottom: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(
                      continent,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.headlineLarge?.copyWith(
                        color: fgColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 36,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Lottie.asset(
                      'assets/animations/globe1.json',
                      height: 170,
                      // let the animation sit on the gradient; no color override
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Empty state when no jobs exist for this continent
  SliverFillRemaining _buildEmptyState(TextTheme tt, ColorScheme cs) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset('assets/animations/empty.json', height: 200),
            const SizedBox(height: 16),
            Text(
              'No jobs available in this continent yet.',
              textAlign: TextAlign.center,
              style: tt.bodyLarge?.copyWith(
                color: cs.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
