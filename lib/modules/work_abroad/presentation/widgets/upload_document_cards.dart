import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:dashed_circular_progress_bar/dashed_circular_progress_bar.dart';
import 'package:shimmer/shimmer.dart';

final List<Map<String, dynamic>> documents = const [
  {'title': 'CV', 'subtitle': 'Upload your latest CV', 'progress': 80},
  {'title': 'Passport', 'subtitle': 'Scan of your passport ID page', 'progress': 100},
  {'title': 'Driving License', 'subtitle': 'Upload your driver\'s license', 'progress': 40},
];

const double uniformCardHeight = 190;

SliverWaterfallFlow buildDocumentGrid() {
  return SliverWaterfallFlow(
    delegate: SliverChildBuilderDelegate(
          (context, index) {
        final cs = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        final doc = documents[index];
        final int progress = doc['progress'] as int? ?? 0;
        final String title = doc['title'] as String? ?? '';
        final String subtitle = doc['subtitle'] as String? ?? '';

        return GestureDetector(
          onTap: () {
            switch (title) {
              case 'CV':
                context.push('/upload/cv');
                break;
              case 'Passport':
                context.push('/upload/passport');
                break;
              case 'Driving License':
                context.push('/upload/driving-license');
                break;
            }
          },
          child: Container(
            height: uniformCardHeight,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              border: Border.all(color: cs.outlineVariant, width: 1.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.fileUp, color: cs.primary, size: 24),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: cs.onSurface.withOpacity(0.7),
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Upload',
                          style: textTheme.labelLarge?.copyWith(
                            fontSize: 13,
                            color: cs.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.arrow_upward, size: 18, color: cs.primary),
                      ],
                    ),
                    DashedCircularProgressBar(
                      width: 26,
                      height: 26,
                      progress: progress.toDouble(), // 0..100
                      foregroundStrokeWidth: 4,
                      backgroundStrokeWidth: 4,
                      backgroundColor: cs.surfaceVariant,
                      foregroundColor: cs.primary,
                      animation: true,
                      seekColor: cs.onSurface,
                      seekSize: 3,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
      childCount: documents.length,
    ),
    gridDelegate: const SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
    ),
  );
}

SliverWaterfallFlow buildShimmerGrid() {
  return SliverWaterfallFlow(
    delegate: SliverChildBuilderDelegate(
          (context, index) {
        final theme = Theme.of(context);
        final cs = theme.colorScheme;
        final bool isDark = cs.brightness == Brightness.dark;

        // Pick shimmer tones that work in both modes
        final baseColor = isDark
            ? cs.surfaceVariant.withOpacity(0.25)
            : cs.surfaceVariant.withOpacity(0.6);
        final highlightColor = isDark
            ? cs.surface.withOpacity(0.25)
            : cs.surface.withOpacity(0.85);

        return Shimmer.fromColors(
          baseColor: baseColor,
          highlightColor: highlightColor,
          child: Container(
            height: uniformCardHeight,
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outlineVariant),
            ),
          ),
        );
      },
      childCount: documents.length,
    ),
    gridDelegate: const SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
    ),
  );
}
