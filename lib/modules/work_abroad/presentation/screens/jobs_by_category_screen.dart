// lib/modules/work_abroad/presentation/screens/jobs_by_category_screen.dart
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../models/jobs/work_abroad_job_model.dart';
import '../../providers/work_abroad_jobs_provider.dart';
import '../widgets/job_card.dart'; // contains JobCard & JobCardSkeleton

class JobsByCategoryScreen extends ConsumerWidget {
  final int categoryId;
  final String categoryName;

  const JobsByCategoryScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ Correct: jobsByCategoryProvider returns AsyncValue<WorkAbroadJobsApiResponse>
    final jobsAsync = ref.watch(jobsByCategoryProvider(categoryId));

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ), // ✅ Smooth scroll physics
        slivers: [
          _buildHeader(categoryName, tt, cs, isDark),

          jobsAsync.when(
            loading: () => _buildShimmerLoadingList(), // ✅ shimmer while loading
            error: (err, _) => _buildErrorState(err.toString(), tt, cs, ref),
            data: (resp) {
              final List<WorkAbroadJobModel> jobs = resp.data.jobs;

              if (jobs.isEmpty) {
                return _buildEmptyState(tt, cs);
              }

              return SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.separated(
                  itemCount: jobs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final job = jobs[index];
                    return JobCard(
                      job: job,
                      onTap: () =>
                          context.push('/work-abroad/job/${job.id}', extra: job),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Header with gradient & autosizing title
  SliverAppBar _buildHeader(
      String category,
      TextTheme tt,
      ColorScheme cs,
      bool isDark,
      ) {
    final gradient = isDark
        ? LinearGradient(
      colors: [const Color(0xFF0D2A52), cs.surface],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    )
        : LinearGradient(
      colors: [cs.primary.withOpacity(0.20), cs.primary],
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
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: AutoSizeText(
                      category,
                      maxLines: 1,
                      minFontSize: 18,
                      maxFontSize: 28,
                      overflow: TextOverflow.ellipsis,
                      style: tt.headlineLarge?.copyWith(
                        color: fgColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 28,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ✨ Shimmer loading list using JobCardSkeleton
  SliverPadding _buildShimmerLoadingList() {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList.separated(
        itemCount: 6,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => const JobCardSkeleton(),
      ),
    );
  }

  /// ⚠️ Error state
  SliverFillRemaining _buildErrorState(
      String message,
      TextTheme tt,
      ColorScheme cs,
      WidgetRef ref,
      ) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: cs.error, size: 50),
            const SizedBox(height: 12),
            Text(
              'Failed to load jobs.',
              style: tt.titleMedium?.copyWith(color: cs.error),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => ref.refresh(jobsByCategoryProvider(categoryId)),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  /// 🧺 Empty state
  SliverFillRemaining _buildEmptyState(TextTheme tt, ColorScheme cs) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset('assets/animations/not_found.json', height: 200),
            const SizedBox(height: 16),
            Text(
              'No jobs available in this category yet.',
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
