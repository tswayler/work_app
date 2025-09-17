import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:timelines_plus/timelines_plus.dart';

const Color approvedColor = Color(0xFF34C759); // iOS green
const Color pendingColor = Color(0xFFFF9500);  // iOS orange

void showTimesheetTimelineModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _CupertinoTimelineModal(),
  );
}

class _CupertinoTimelineModal extends StatefulWidget {
  const _CupertinoTimelineModal();

  @override
  State<_CupertinoTimelineModal> createState() => _CupertinoTimelineModalState();
}

class _CupertinoTimelineModalState extends State<_CupertinoTimelineModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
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
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return FadeTransition(
      opacity: _fade,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            color: cs.surface.withOpacity(0.85),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  height: 5,
                  width: 48,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: cs.onSurface.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),

                // Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Timesheet Timeline",
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: "Close",
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(LucideIcons.x, color: cs.onSurface.withOpacity(0.7)),
                    ),
                  ],
                ),
                const Divider(height: 24),

                // Timeline
                Flexible(
                  child: Timeline.tileBuilder(
                    theme: TimelineThemeData(
                      direction: Axis.vertical,
                      nodePosition: 0.1,
                      connectorTheme: ConnectorThemeData(
                        color: cs.outlineVariant,
                        thickness: 2,
                      ),
                      indicatorTheme: const IndicatorThemeData(
                        size: 22, // dot size slightly bigger
                      ),
                    ),
                    builder: TimelineTileBuilder.connected(
                      itemCount: _timelineData.length,
                      connectionDirection: ConnectionDirection.before,
                      indicatorBuilder: (context, index) {
                        final item = _timelineData[index];
                        final color = item['color'] as Color;
                        final icon = item['icon'] as IconData;

                        return Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color,
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.35),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              )
                            ],
                          ),
                          child: Icon(icon, size: 28, color: Colors.white), // 🔥 bigger icon
                        );
                      },
                      connectorBuilder: (context, index, __) {
                        final color = _timelineData[index]['color'] as Color;
                        return SolidLineConnector(color: color.withOpacity(0.4));
                      },
                      contentsBuilder: (context, index) {
                        final item = _timelineData[index];
                        return Padding(
                          padding: const EdgeInsets.only(left: 16, bottom: 14), // tighter spacing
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
              ],
            ),
          ),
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
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final isPending = status.toLowerCase() == 'pending';

    return Container(
      padding: const EdgeInsets.all(14), // 🔹 compact padding
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date & Status
          Row(
            children: [
              Expanded(
                child: Text(
                  date,
                  style: t.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface.withOpacity(0.75),
                  ),
                ),
              ),
              _StatusChip(
                label: status,
                color: color,
                icon: isPending ? LucideIcons.hourglass : LucideIcons.check,
              ),
            ],
          ),
          const SizedBox(height: 28), // 🔹 tighter spacing
          // Description
          Text(
            description,
            style: t.bodyMedium?.copyWith(
              height: 1.3,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          // Level row
          Row(
            children: [
              Icon(LucideIcons.badgeCheck,
                  size: 16, color: cs.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  level,
                  style: t.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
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
  final IconData icon;

  const _StatusChip({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: ShapeDecoration(
        color: color,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.white,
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
