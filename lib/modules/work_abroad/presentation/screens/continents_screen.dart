import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../models/job_continent_model.dart';
import '../../providers/work_abroad_job_continent_provider.dart';

class ContinentsScreen extends ConsumerWidget {
  const ContinentsScreen({super.key});

  static const double _cardHeight = 180;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final continentsAsync = ref.watch(workAbroadJobContinentProvider);

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    void _retry() => ref.refresh(workAbroadJobContinentProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Jobs by Continent'),
        centerTitle: true,
        backgroundColor: isDark ? cs.surface : cs.primary,
        foregroundColor: isDark ? cs.onSurface : cs.onPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: continentsAsync.when(
          loading: () => _buildShimmerGrid(theme),
          error: (err, _) => _buildErrorState(
            err.toString(),
            onRetry: _retry,
            cs: cs,
            tt: tt,
          ),
          data: (continents) {
            if (continents.isEmpty) {
              return _buildEmptyState(cs, tt);
            }

            return RefreshIndicator(
              onRefresh: () async => _retry(),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: AnimationLimiter(
                  child: WaterfallFlow.builder(
                    gridDelegate: const SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: continents.length,
                    itemBuilder: (context, index) {
                      final continent = continents[index];
                      return AnimationConfiguration.staggeredGrid(
                        position: index,
                        columnCount: 2,
                        duration: const Duration(milliseconds: 400),
                        child: ScaleAnimation(
                          child: FadeInAnimation(
                            child: _buildContinentCard(context, theme, continent),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContinentCard(
      BuildContext context,
      ThemeData theme,
      JobContinentModel continent,
      ) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return Hero(
      tag: 'continent-${continent.id}',
      child: GestureDetector(
        onTap: () {
          context.pushNamed(
            'work-abroad-jobs-by-continent',
            pathParameters: {'id': continent.id.toString()},
            queryParameters: {'name': continent.name},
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
              Icon(Icons.public_rounded, color: cs.primary, size: 26),
              const SizedBox(height: 10),
              Text(
                continent.name,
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
                  Expanded(
                    child: Text(
                      '${continent.jobsCount ?? 0} jobs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.arrow_forward_ios_rounded, size: 14, color: cs.primary),
                ],
              ),

            ],
          ),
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

  Widget _buildErrorState(
      String message, {
        required VoidCallback onRetry,
        required ColorScheme cs,
        required TextTheme tt,
      }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: cs.error, size: 50),
            const SizedBox(height: 12),
            Text('Failed to load continents.', style: tt.titleMedium?.copyWith(color: cs.error)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme cs, TextTheme tt) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          Text(
            'No continents available yet.',
            style: tt.bodyLarge?.copyWith(color: cs.onSurface.withOpacity(0.6)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
