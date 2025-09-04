import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:timelines_plus/timelines_plus.dart';

const Color approvedColor = Color(0xFF4CAF50);
const Color pendingColor = Color(0xFFFF9800);

void showTimesheetTimelineModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AnimatedTimelineModal(),
  );
}

class _AnimatedTimelineModal extends StatefulWidget {
  const _AnimatedTimelineModal();

  @override
  State<_AnimatedTimelineModal> createState() => _AnimatedTimelineModalState();
}

class _AnimatedTimelineModalState extends State<_AnimatedTimelineModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return FadeTransition(
      opacity: _fade,
      child: SafeArea(
        top: false,
        child: Wrap(
          children: [
            GFCard(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(20),
              title: GFListTile(
                title: Center(
                  child: Container(
                    height: 5,
                    width: 50,
                    decoration: BoxDecoration(
                      color: cs.outlineVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                subTitle: const SizedBox(height: 10),
              ),
              content: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 360;

                  // Indicators pinned to the extreme left
                  const nodePos = 0.02;

                  // ⬆️ Increased indicator sizes ONLY
                  final double indicatorSize = isCompact ? 36.0 : 44.0;
                  final double connectorThickness = isCompact ? 3.0 : 3.5;

                  return SizedBox(
                    height: MediaQuery.of(context).size.height * 0.84,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header row
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Timesheet Timeline',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Close',
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: Icon(LucideIcons.x, color: cs.onSurface.withOpacity(0.7)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Divider(
                          thickness: 1,
                          height: 24,
                          color: cs.outlineVariant,
                        ),

                        // TIMELINE
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 0, right: 0),
                            child: Timeline.tileBuilder(
                              theme: TimelineThemeData(
                                direction: Axis.vertical,
                                nodePosition: nodePos,
                                connectorTheme: ConnectorThemeData(
                                  color: cs.outline.withOpacity(0.25),
                                  thickness: connectorThickness, // unchanged
                                ),
                                indicatorTheme: IndicatorThemeData(
                                  size: indicatorSize, // bigger dots
                                ),
                              ),
                              builder: TimelineTileBuilder.connected(
                                itemCount: _timelineData.length,
                                connectionDirection: ConnectionDirection.before,
                                indicatorBuilder: (context, index) {
                                  final item = _timelineData[index];
                                  final Color color = item['color'] as Color;
                                  final IconData icon = item['icon'] as IconData;

                                  return DotIndicator(
                                    color: color,
                                    child: Icon(
                                      icon,
                                      size: indicatorSize * 0.58, // scale icon to new size
                                      color: Colors.white,
                                    ),
                                  );
                                },
                                connectorBuilder: (context, index, __) {
                                  final Color color = (_timelineData[index]['color'] as Color);
                                  return SolidLineConnector(
                                    color: color.withOpacity(0.30),
                                    thickness: connectorThickness,
                                  );
                                },
                                contentsBuilder: (context, index) {
                                  final item = _timelineData[index];
                                  return Padding(
                                    // slim gap between line and card
                                    padding: EdgeInsets.only(
                                      left: isCompact ? 10 : 12,
                                      right: isCompact ? 0 : 2,
                                      bottom: isCompact ? 14 : 18,
                                    ),
                                    child: _TimelineCard(
                                      date: item['date'] as String,
                                      description: item['description'] as String,
                                      level: item['level'] as String,
                                      status: item['status'] as String,
                                      color: item['color'] as Color,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  final String date;
  final String description;
  final String level;
  final String status;
  final Color color;

  const _TimelineCard({
    required this.date,
    required this.description,
    required this.level,
    required this.status,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final bool isPending = status.toLowerCase() == 'pending';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isPending ? color : cs.outline).withOpacity(isPending ? 0.45 : 0.35),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date (smaller) + status chip
          Row(
            children: [
              Expanded(
                child: Text(
                  date,
                  style: t.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface.withOpacity(0.95),
                  ),
                ),
              ),
              _StatusChip(
                label: status,
                color: color,
                textColor: Colors.white,
                icon: isPending ? LucideIcons.hourglass : LucideIcons.check,
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Description
          Text(
            description,
            style: t.textTheme.bodyMedium?.copyWith(
              color: cs.onSurface.withOpacity(0.75),
              height: 1.3,
            ),
          ),
          const Divider(height: 22),
          // Level row
          Row(
            children: [
              Icon(LucideIcons.badgeCheck, size: 16, color: cs.onSurface.withOpacity(0.6)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  level,
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurface.withOpacity(0.9),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final IconData icon;

  const _StatusChip({
    required this.label,
    required this.color,
    required this.textColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: ShapeDecoration(
        color: color,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

final List<Map<String, dynamic>> _timelineData = [
  {
    'date': '17th June 2023, 9:49 PM',
    'description': 'Entered by FRANCIS ENNIN',
    'level': 'Entry Level',
    'status': 'Approved',
    'color': approvedColor,
    'icon': LucideIcons.checkCircle,
  },
  {
    'date': '18th June 2023, 1:36 PM',
    'description': 'Approved by EMMANUEL BUGYAI',
    'level': 'District Manager Level',
    'status': 'Approved',
    'color': approvedColor,
    'icon': LucideIcons.checkCircle,
  },
  {
    'date': '30th June 2023, 1:40 PM',
    'description': 'Approved Automatically',
    'level': 'HQ M&E Manager Level',
    'status': 'Approved',
    'color': approvedColor,
    'icon': LucideIcons.checkCircle,
  },
  {
    'date': '3rd July 2023, 1:51 PM',
    'description': 'Pending Approval by HQ Beneficiary Head',
    'level': 'HQ M&E Beneficiary Head Level',
    'status': 'Pending',
    'color': pendingColor,
    'icon': LucideIcons.hourglass,
  },
];
