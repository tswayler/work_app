import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../models/job_continent_model.dart';
import '../../providers/work_abroad_job_continent_provider.dart';
import '../../providers/work_abroad_jobs_provider.dart'
    show workAbroadJobsControllerProvider; // 🔁 refresh the source provider
import '../widgets/timeout_widget.dart';

class ContinentsScreen extends ConsumerWidget {
  const ContinentsScreen({super.key});

  static const double fixedCardHeight = 180;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final continentsAsync = ref.watch(workAbroadJobContinentProvider);

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    // AppBar uses brand in light; neutral surface in dark for contrast
    final appBarBg = isDark ? cs.surface : cs.primary;
    final appBarFg = isDark ? cs.onSurface : cs.onPrimary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Jobs by Continent', style: tt.titleLarge?.copyWith(color: appBarFg)),
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
      ),
      body: continentsAsync.when(
        loading: () => _buildShimmerGrid(theme),
        error: (err, _) {
          final errorMessage = err.toString();
          final isTimeout = errorMessage.contains('timeout');

          if (isTimeout) {
            return TimeoutWidget(
              onRetry: () => ref.refresh(workAbroadJobsControllerProvider),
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
                    'Failed to load continents.\n$errorMessage',
                    textAlign: TextAlign.center,
                    style: tt.bodyLarge?.copyWith(color: cs.onSurface),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => ref.refresh(workAbroadJobsControllerProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },
        data: (continents) {
          if (continents.isEmpty) {
            return Center(
              child: Text(
                'No continents available.',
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
                itemCount: continents.length,
                itemBuilder: (context, index) {
                  final continent = continents[index];
                  return AnimationConfiguration.staggeredGrid(
                    position: index,
                    columnCount: 2,
                    duration: const Duration(milliseconds: 500),
                    child: ScaleAnimation(
                      curve: Curves.easeInOutBack,
                      child: FadeInAnimation(
                        child: _buildContinentCard(continent, theme, context),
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

  Widget _buildContinentCard(
      JobContinentModel continent,
      ThemeData theme,
      BuildContext context,
      ) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    // Blue accents in light; lighter/legible accents in dark
    final accent = isDark ? cs.onSurface : cs.primary;
    final borderColor = cs.outlineVariant;

    return Hero(
      tag: 'continent-${continent.name}',
      child: GestureDetector(
        onTap: () {
          context.pushNamed(
            'jobs-by-continent',
            pathParameters: {
              'continentId': continent.id.toString(),
              'continentName': continent.name,
            },
          );
        },
        child: Container(
          height: fixedCardHeight,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border.all(color: borderColor, width: 1.4),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.mapPin, color: accent, size: 24),
              const SizedBox(height: 12),
              Text(
                continent.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.titleMedium?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${continent.jobsCount ?? 0} jobs available',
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
            baseColor: cs.outlineVariant.withOpacity(0.30),
            highlightColor: cs.outlineVariant.withOpacity(0.10),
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
}
