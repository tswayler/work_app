import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getwidget/getwidget.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import '../../providers/timesheet_provider.dart';
import 'timesheet_timeline_modal.dart';

/// Main Modal Trigger
void showTimesheetModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: const _AnimatedTimesheetModal(),
    ),
  );
}

/// Modal Wrapper
class _AnimatedTimesheetModal extends StatefulWidget {
  const _AnimatedTimesheetModal();

  @override
  State<_AnimatedTimesheetModal> createState() => _AnimatedTimesheetModalState();
}

class _AnimatedTimesheetModalState extends State<_AnimatedTimesheetModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(milliseconds: 500))
      ..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _contentHeightFactor => 0.70;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final mutedIcon = cs.onSurface.withOpacity(0.65);

    return FadeTransition(
      opacity: _fade,
      child: Wrap(
        children: [
          GFCard(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(20),
            title: GFListTile(
              title: Center(
                child: Container(
                  height: 8,
                  width: 48,
                  decoration: BoxDecoration(
                    color: cs.outlineVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              subTitle: const SizedBox(height: 10),
            ),
            content: SizedBox(
              height: MediaQuery.of(context).size.height * _contentHeightFactor,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 6, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Timesheet Overview',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: Icon(LucideIcons.x, color: mutedIcon),
                        ),
                      ],
                    ),
                  ),

                  // ✅ Animated Details Grid
                  const _AnimatedEntry(
                    delayMs: 0,
                    child: _DetailsGrid(),
                  ),
                  const SizedBox(height: 12),

                  // ✅ Timeline Section
                  _AnimatedEntry(
                    delayMs: 120,
                    child: GestureDetector(
                      onTap: () => showTimesheetTimelineModal(context),
                      child: const _StatusTile(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}



/// Animated Slide + Fade Wrapper
class _AnimatedEntry extends StatefulWidget {
  final Widget child;
  final int delayMs;
  final Duration duration;
  final Offset beginOffset; // where the slide starts from

  const _AnimatedEntry({
    required this.child,
    this.delayMs = 0,
    this.duration = const Duration(milliseconds: 500), // ✅ default value
    this.beginOffset = const Offset(0, 0.1),          // ✅ default value
  });

  @override
  State<_AnimatedEntry> createState() => _AnimatedEntryState();
}


class _AnimatedEntryState extends State<_AnimatedEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    final curve = CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeOutCubic,
    );

    _fade = Tween<double>(begin: 0, end: 1).animate(curve);
    _slide = Tween<Offset>(begin: widget.beginOffset, end: Offset.zero).animate(curve);

    // Start after an optional delay
    if (widget.delayMs > 0) {
      Future.delayed(Duration(milliseconds: widget.delayMs), () {
        if (mounted) _ctrl.forward();
      });
    } else {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}


/// Timesheet Details Grid (Dynamic Data)
class _DetailsGrid extends ConsumerWidget {
  const _DetailsGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timesheet = ref.watch(timesheetProvider);
    final theme = Theme.of(context);

    if (timesheet == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            "No timesheet data available",
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    final tiles = <Widget>[
      DetailStatCard(
        icon: LucideIcons.briefcase,
        label: 'Job/Activity',
        value: timesheet.jobActivity,
      ),
      DetailStatCard(
        icon: LucideIcons.calendar,
        label: 'Days at Post',
        value: '${timesheet.daysAtPost}',
        trailingBadge: const _Badge(text: 'This Month'),
      ),
      DetailStatCard(
        icon: LucideIcons.calendarX,
        label: 'Days Absent',
        value: '${timesheet.daysAbsent}',
        valueColor: Colors.orange,
      ),
      DetailStatCard(
        icon: LucideIcons.plusCircle,
        label: 'Excess Days at Post',
        value: '${timesheet.excessDaysAtPost}',
        valueColor: Colors.green,
      ),
      DetailStatCard(
        icon: LucideIcons.clock,
        label: 'Punctuality',
        value: timesheet.punctuality,
        trailingBadge: const _Badge(text: 'On Time'),
      ),
      DetailStatCard(
        icon: LucideIcons.smile,
        label: 'Attitude',
        value: timesheet.attitude,
        valueColor: Colors.green,
        trailingBadge: const _Badge(text: 'Top'),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: LayoutGrid(
        columnSizes: [1.fr, 1.fr],
        rowSizes: List.filled((tiles.length / 2).ceil(), auto),
        rowGap: 12,
        columnGap: 12,
        children: tiles,
      ),
    );
  }
}

/// Status Tile with Timeline Preview
class _StatusTile extends StatefulWidget {
  const _StatusTile();

  @override
  State<_StatusTile> createState() => _StatusTileState();
}

class _StatusTileState extends State<_StatusTile> with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4800),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final mutedIcon = cs.onSurface.withOpacity(0.65);

    final List<Map<String, String>> timelineData = [
      {
        'date': '17th June 2023, 9:49 PM',
        'description': 'Entered by FRANCIS ENNIN',
        'status': 'Approved',
      },
      {
        'date': '18th June 2023, 1:36 PM',
        'description': 'Approved by EMMANUEL BUGYAI at District Manager Level',
        'status': 'Approved',
      },
      {
        'date': '22nd June 2023, 1:40 PM',
        'description': 'Approved Automatically at Regional M&E Level',
        'status': 'Approved',
      },
      {
        'date': '3rd July 2023, 1:51 PM',
        'description': 'Pending at HQ M&E Beneficiary Head Level',
        'status': 'Pending',
      },
    ];

    final pendingStep = timelineData.firstWhere(
          (step) => step['status'] == 'Pending',
      orElse: () => <String, String>{},
    );

    final hasPending = pendingStep.isNotEmpty;
    final statusText = hasPending ? 'Pending' : 'Approved';
    final headline = hasPending
        ? 'Next Step: ${pendingStep['description']}'
        : 'All Steps Approved';
    final headlineColor = hasPending ? Colors.orange : cs.onSurface;
    final chipBg =
    hasPending ? Colors.orange.withOpacity(0.12) : Colors.green.withOpacity(0.12);
    final chipBorder = hasPending ? Colors.orange : Colors.green;
    final chipIcon = hasPending ? LucideIcons.hourglass : LucideIcons.checkCircle;

    final isDark = theme.brightness == Brightness.dark;
    final midOpacity = isDark ? 0.10 : 0.18;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.outline.withOpacity(0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 36,
                      width: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.red, width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: Icon(LucideIcons.workflow, size: 20, color: mutedIcon),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Next Step',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _StatusChip(
                      text: statusText,
                      icon: chipIcon,
                      bgColor: chipBg,
                      borderColor: chipBorder,
                      textColor: hasPending
                          ? Colors.orange.shade900
                          : Colors.green.shade900,
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.chevron_right, color: mutedIcon),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  headline,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: headlineColor,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AnimatedBuilder(
                  animation: _shimmer,
                  builder: (context, _) {
                    final t = _shimmer.value;
                    final sweepAlignX = -9.0 + 18.0 * t;   // 👈 stays inside card (-1 → +1)
                    return FractionallySizedBox(
                      alignment: Alignment(sweepAlignX, 0),
                      widthFactor: 0.8,                   // thinner, smoother streak
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.amberAccent.withOpacity(0.0),
                              Colors.amberAccent.withOpacity(0.15),
                              Colors.amber.withOpacity(0.0),
                            ],
                            stops: const [0.2, 0.5, 0.8], // more natural fade
                          ),
                        ),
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
  }
}

/// Status Chip Styling
class _StatusChip extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;

  const _StatusChip({
    required this.text,
    required this.icon,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: borderColor, width: 1)),
        color: bgColor,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: textColor,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Individual Stat Card Widget
class DetailStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailingBadge;

  const DetailStatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.trailingBadge,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final mutedIcon = cs.onSurface.withOpacity(0.65);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: cs.outline.withOpacity(0.5), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red, width: 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 20, color: mutedIcon),
                ),
                const Spacer(),
                if (trailingBadge != null) trailingBadge!,
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.labelLarge?.copyWith(
                color: cs.onSurface.withOpacity(0.8),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: t.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: valueColor ?? cs.onSurface,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Badge Widget for Labels
class _Badge extends StatelessWidget {
  final String text;
  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: cs.outline.withOpacity(0.5))),
        color: cs.surfaceContainerHighest.withOpacity(0.5),
      ),
      child: Text(
        text,
        style: t.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: cs.onSurface.withOpacity(0.8),
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
