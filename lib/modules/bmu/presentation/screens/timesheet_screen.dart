import 'package:flutter/material.dart';
import 'package:timeline_tile/timeline_tile.dart';

class TimesheetScreen extends StatelessWidget {
  const TimesheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: colorScheme.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Title section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "Start your Free Week and gain 2+ hours back",
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Timeline Section
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              children: [
                _buildTimelineTile(
                  context,
                  title: "Get your Focus Diagnosis",
                  description: "You successfully started your journey",
                  isFirst: true,
                  isCompleted: true,
                ),
                _buildTimelineTile(
                  context,
                  title: "Today: Improve Your Focus",
                  description: "Block Apps automatically, get your detailed stats and stay on track",
                  isCompleted: true,
                ),
                _buildTimelineTile(
                  context,
                  title: "Day 6: See first results",
                  description: "We'll send you a notification with a report to see how you improved this week",
                ),
                _buildTimelineTile(
                  context,
                  title: "Day 7: Trial Ends",
                  description: "Your subscription will start on day 7. Cancel anytime within 24hrs",
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineTile(
      BuildContext context, {
        required String title,
        required String description,
        bool isFirst = false,
        bool isLast = false,
        bool isCompleted = false,
      }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final indicatorColor = isCompleted ? Colors.green : Colors.grey.shade400;

    return TimelineTile(
      isFirst: isFirst,
      isLast: isLast,
      indicatorStyle: IndicatorStyle(
        width: 28,
        color: indicatorColor,
        iconStyle: IconStyle(
          iconData: isCompleted ? Icons.check : Icons.circle,
          color: Colors.white,
        ),
      ),
      beforeLineStyle: const LineStyle(
        color: Colors.green,
        thickness: 2,
      ),
      afterLineStyle: const LineStyle(
        color: Colors.green,
        thickness: 2,
      ),
      endChild: Padding(
        padding: const EdgeInsets.only(left: 16, top: 8, bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: textTheme.bodyMedium?.copyWith(
                color: textTheme.bodyMedium?.color?.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
