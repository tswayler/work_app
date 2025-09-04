import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../models/job_category_model.dart';
import '../../providers/work_abroad_job_category_provider.dart';
import '../widgets/timeout_widget.dart';

class WorkAbroadCategoryScreen extends ConsumerWidget {
  const WorkAbroadCategoryScreen({super.key});

  static const double fixedCardHeight = 180.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(workAbroadJobCategoryProvider);

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    final appBarBg = isDark ? cs.surface : cs.primary;
    final appBarFg = isDark ? cs.onSurface : cs.onPrimary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Jobs by Category', style: tt.titleLarge?.copyWith(color: appBarFg)),
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: categoriesAsync.when(
        loading: () => _buildShimmerGrid(theme),
        error: (err, stack) {
          final message = err.toString();
          final isTimeout = message.contains('timeout');

          if (isTimeout) {
            return TimeoutWidget(
              onRetry: () => ref.refresh(workAbroadJobCategoryProvider),
            );
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 48, color: cs.error),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load categories.\n$message',
                    textAlign: TextAlign.center,
                    style: tt.bodyLarge?.copyWith(color: cs.onSurface),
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
        },
        data: (categories) {
          if (categories.isEmpty) {
            return Center(
              child: Text(
                'No categories available right now.',
                style: tt.bodyLarge?.copyWith(color: cs.onSurface.withOpacity(.7)),
              ),
            );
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
                    duration: const Duration(milliseconds: 500),
                    child: ScaleAnimation(
                      curve: Curves.easeInOutBack,
                      child: FadeInAnimation(
                        child: _buildCategoryCard(category, theme, context),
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

  Widget _buildCategoryCard(
      JobCategoryModel category,
      ThemeData theme,
      BuildContext context,
      ) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    // Blue accents in light; lighter/legible accents in dark
    final accent = isDark ? cs.onSurface : cs.primary;
    final heroTag = 'category-${category.name}';

    return GestureDetector(
      onTap: () {
        context.push(
          '/work-abroad/jobs/category/${category.id}?name=${Uri.encodeComponent(category.name)}',
        );
      },
      child: Container(
        height: fixedCardHeight,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: cs.outlineVariant, width: 1.4),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(_pickCategoryIcon(category.name), color: accent, size: 26),
            const SizedBox(height: 12),
            Hero(
              tag: heroTag,
              child: Material(
                color: Colors.transparent,
                child: Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${category.jobsCount ?? 0} jobs available',
              style: tt.bodyMedium?.copyWith(
                color: cs.onSurface.withOpacity(0.7),
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Explore',
                  style: tt.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
                Icon(Icons.arrow_forward, size: 18, color: accent),
              ],
            ),
          ],
        ),
      ),
    );
  }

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
              height: fixedCardHeight,
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.outlineVariant),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _pickCategoryIcon(String name) {
    switch (name.toLowerCase()) {
      case 'healthcare':
        return LucideIcons.heartPulse;
      case 'it & software':
        return LucideIcons.laptop;
      case 'construction':
        return LucideIcons.hammer;
      case 'logistics':
        return LucideIcons.truck;
      case 'education':
        return LucideIcons.bookOpen;
      case 'hospitality':
        return LucideIcons.hotel;
      case 'engineering':
        return LucideIcons.settings2;
      default:
        return LucideIcons.briefcase;
    }
  }
}
