import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timelines_plus/timelines_plus.dart';

import '../../models/job_application.dart';

class TrackingPage extends StatelessWidget {
  final JobApplication app;
  const TrackingPage({super.key, required this.app});

  int get _currentStep {
    final s = app.status.toLowerCase();
    if (s.contains('decision') || s.contains('offer') || s.contains('accept')) return 3;
    if (s.contains('interview')) return 2;
    if (s.contains('review')) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final screenH   = MediaQuery.of(context).size.height;

    const steps = [
      {'title': 'Application Sent', 'subtitle': 'We’ve received your application.'},
      {'title': 'Under Review',     'subtitle': 'The employer is reviewing your application.'},
      {'title': 'Interview',        'subtitle': 'You may be contacted for an interview.'},
      {'title': 'Decision',         'subtitle': 'Final decision will be shared soon.'},
    ];

    // Layout constants
    const nodePos    = 0.07;
    const dotSize    = 28.0;
    const iconSize   = 14.0;
    const linePx     = 3.0;
    const itemExtent = 100.0;
    const stepGap    = 8.0;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: screenH * 0.90),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Application Tracking',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'You applied to ${app.title} at ${app.company} on '
                    '${DateFormat.yMMMMd().format(app.appliedDate)}.',
                style: textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 24),

              TimelineTheme(
                data: TimelineThemeData(
                  nodePosition: nodePos,
                  connectorTheme: ConnectorThemeData(thickness: linePx),
                  indicatorTheme: IndicatorThemeData(size: dotSize),
                ),
                child: FixedTimeline.tileBuilder(
                  builder: TimelineTileBuilder.connected(
                    itemCount: steps.length,
                    contentsAlign: ContentsAlign.basic,
                    connectionDirection: ConnectionDirection.before,
                    itemExtentBuilder: (_, __) => itemExtent + stepGap,

                    connectorBuilder: (_, index, __) {
                      final active = index <= _currentStep;
                      return SolidLineConnector(
                        color: active ? cs.primary : cs.outlineVariant,
                      );
                    },

                    indicatorBuilder: (_, index) {
                      final active = index <= _currentStep;
                      return active
                          ? DotIndicator(
                        size: dotSize,
                        color: cs.primary,
                        child: Icon(Icons.check,
                            size: iconSize, color: cs.onPrimary),
                      )
                          : DotIndicator(size: dotSize, color: cs.outlineVariant);
                    },

                    contentsBuilder: (_, index) {
                      final step = steps[index];
                      final highlight = index == _currentStep;

                      return Padding(
                        padding: const EdgeInsets.only(left: 12, right: 12, bottom: stepGap),
                        child: SizedBox(
                          height: itemExtent,
                          width: double.infinity,
                          child: _StepCard(
                            title: step['title']!,
                            subtitle: step['subtitle']!,
                            highlight: highlight,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool highlight;
  const _StepCard({required this.title, required this.subtitle, required this.highlight});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight ? cs.primary.withOpacity(0.10) : cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? cs.primary.withOpacity(0.4) : cs.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: highlight ? cs.primary : cs.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
