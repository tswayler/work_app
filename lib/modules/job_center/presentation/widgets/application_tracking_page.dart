import 'dart:math' as math;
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
    final screenH   = MediaQuery.of(context).size.height;

    const steps = [
      {'title': 'Application Sent', 'subtitle': 'We’ve received your application.'},
      {'title': 'Under Review',     'subtitle': 'The employer is reviewing your application.'},
      {'title': 'Interview',        'subtitle': 'You may be contacted for an interview.'},
      {'title': 'Decision',         'subtitle': 'Final decision will be shared soon.'},
    ];

    // Visual tuning
    const nodePos    = 0.08;
    const dotSize    = 44.0;
    const iconSize   = 22.0;
    const linePx     = 4.0;
    const itemExtent = 120.0;
    const stepGap    = 12.0;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: screenH * 0.90),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + close
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Application Tracking',
                            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                          'You applied to ${app.title} at ${app.company} on '
                              '${DateFormat.yMMMMd().format(app.appliedDate)}.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              TimelineTheme(
                data:  TimelineThemeData(
                  nodePosition: nodePos,
                  connectorTheme: ConnectorThemeData(thickness: linePx),
                  indicatorTheme: IndicatorThemeData(size: dotSize),
                ),
                child: FixedTimeline.tileBuilder(
                  builder: TimelineTileBuilder.connected(
                    itemCount: steps.length,
                    contentsAlign: ContentsAlign.basic,
                    connectionDirection: ConnectionDirection.before,
                    // Keep uniform height so the line is straight
                    itemExtentBuilder: (_, __) => itemExtent + stepGap,

                    connectorBuilder: (_, index, __) {
                      final active = index <= _currentStep;
                      return SolidLineConnector(
                        color: active ? _completeColor : _todoColor,
                      );
                    },

                    indicatorBuilder: (_, index) {
                      final active = index <= _currentStep;
                      return active
                          ? const DotIndicator(
                        size: dotSize,
                        color: _completeColor,
                        child: Icon(Icons.check, size: iconSize, color: Colors.white),
                      )
                          : const DotIndicator(size: dotSize, color: _todoColor);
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
    final c = t.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? c.primary.withOpacity(0.10) : c.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          if (highlight)
            BoxShadow(
              color: c.primary.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: highlight ? c.primary : t.textTheme.titleMedium?.color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.textTheme.bodySmall?.copyWith(
              color: t.textTheme.bodySmall?.color?.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }
}

const _completeColor = Color(0xFF4CAF50);
const _todoColor     = Color(0xFFBDBDBD);
