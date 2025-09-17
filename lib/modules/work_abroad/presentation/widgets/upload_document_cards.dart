// lib/modules/work_abroad/presentation/widgets/upload_document_cards.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../theme/work_abroad_theme.dart'; // ✅ for extras

final List<Map<String, dynamic>> documents = const [
  {'title': 'CV', 'subtitle': 'Upload your latest CV'},
  {'title': 'Passport', 'subtitle': 'Scan of your passport ID page'},
  {'title': 'Driving License', 'subtitle': 'Upload your driver\'s license'},
];

const double uniformCardHeight = 190;

SliverWaterfallFlow buildDocumentGrid() {
  return SliverWaterfallFlow(
    delegate: SliverChildBuilderDelegate(
          (context, index) {
        final cs = Theme.of(context).colorScheme;
        final tt = Theme.of(context).textTheme;
        final extras = Theme.of(context).extension<WorkAbroadExtraColors>();
        final brightness = Theme.of(context).brightness;

        final doc = documents[index];
        final String title = doc['title'] as String? ?? '';
        final String subtitle = doc['subtitle'] as String? ?? '';

        final bool isDark = brightness == Brightness.dark;
        final Color adaptiveAccent =
        isDark ? cs.onPrimary : cs.primary; // ✅ switch color

        return AnimationConfiguration.staggeredGrid(
          position: index,
          columnCount: 2,
          duration: const Duration(milliseconds: 500),
          child: ScaleAnimation(
            curve: Curves.easeOutBack,
            child: FadeInAnimation(
              child: GestureDetector(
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
                    color: !isDark ? cs.surface : null,
                    gradient: isDark
                        ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        cs.primary.withOpacity(0.25),
                        (extras?.lightHeaderBlend ??
                            cs.surfaceContainerHighest)
                            .withOpacity(0.2),
                      ],
                    )
                        : null,
                    border: Border.all(
                      color: cs.outlineVariant.withOpacity(0.4),
                      width: 1.2,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(LucideIcons.fileUp,
                          color: adaptiveAccent, size: 24), // ✅ adaptive
                      const SizedBox(height: 12),
                      Text(
                        title,
                        style: tt.titleSmall?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: tt.bodySmall?.copyWith(
                          fontSize: 13,
                          color: cs.onSurface.withOpacity(0.7),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Text(
                            'Upload',
                            style: tt.labelLarge?.copyWith(
                              fontSize: 13,
                              color: adaptiveAccent, // ✅ adaptive
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(Icons.arrow_upward,
                              size: 18, color: adaptiveAccent), // ✅ adaptive
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      childCount: documents.length,
    ),
    gridDelegate:
    const SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
    ),
  );
}

