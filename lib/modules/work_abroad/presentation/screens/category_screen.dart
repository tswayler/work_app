import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../models/job_category_model.dart';
import '../../providers/work_abroad_job_category_provider.dart';

/// ✅ This name must match what your router imports/uses.
class WorkAbroadCategoryScreen extends ConsumerWidget {
  const WorkAbroadCategoryScreen({super.key});

  static const double _cardHeight = 160;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCategories = ref.watch(workAbroadJobCategoryProvider);

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Job Categories'),
        centerTitle: true,
        backgroundColor: isDark ? cs.surface : cs.primary,
        foregroundColor: isDark ? cs.onSurface : cs.onPrimary,
        elevation: 0,
      ),
      body: asyncCategories.when(
        loading: () => _buildShimmerGrid(theme),
        error: (err, _) => _buildErrorState(err.toString(), ref, cs, tt),
        data: (categories) {
          if (categories.isEmpty) {
            return _buildEmptyState(cs, tt);
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: AnimationLimiter(
              child: WaterfallFlow.builder(
                gridDelegate: const SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return AnimationConfiguration.staggeredGrid(
                    position: index,
                    columnCount: 2,
                    duration: const Duration(milliseconds: 400),
                    child: ScaleAnimation(
                      child: FadeInAnimation(
                        child: _buildCategoryCard(context, theme, category),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  /// 🧩 Category Card
  Widget _buildCategoryCard(
      BuildContext context,
      ThemeData theme,
      JobCategoryModel category,
      ) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return Hero(
      tag: 'category-${category.id}',
      child: GestureDetector(
        onTap: () {
          // ✅ Matches your router name & params:
          // name: 'work-abroad-jobs-by-category'
          // path: /work-abroad/jobs/category/:id
          context.pushNamed(
            'work-abroad-jobs-by-category',
            pathParameters: {'id': category.id.toString()},
            queryParameters: {'name': category.name},
          );
        },
        child: Container(
          height: _cardHeight,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.work_outline_rounded, color: cs.primary, size: 24),
              const SizedBox(height: 10),
              Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tt.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${category.jobsCount ?? 0} jobs',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, size: 14, color: cs.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 💫 Loading shimmer grid
  Widget _buildShimmerGrid(ThemeData theme) {
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: WaterfallFlow.builder(
        gridDelegate: const SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 6,
        itemBuilder: (_, __) {
          return Shimmer.fromColors(
            baseColor: cs.outlineVariant.withOpacity(0.3),
            highlightColor: cs.outlineVariant.withOpacity(0.1),
            child: Container(
              height: _cardHeight,
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        },
      ),
    );
  }

  /// ⚠️ Error state
  Widget _buildErrorState(
      String message,
      WidgetRef ref,
      ColorScheme cs,
      TextTheme tt,
      ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: cs.error, size: 50),
            const SizedBox(height: 12),
            Text('Failed to load categories.', style: tt.titleMedium?.copyWith(color: cs.error)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => ref.refresh(workAbroadJobCategoryProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  /// 🧺 Empty state
  Widget _buildEmptyState(ColorScheme cs, TextTheme tt) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset('assets/animations/not_found.json', height: 200),
          const SizedBox(height: 16),
          Text(
            'No categories available yet.',
            style: tt.bodyLarge?.copyWith(color: cs.onSurface.withOpacity(0.6)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
