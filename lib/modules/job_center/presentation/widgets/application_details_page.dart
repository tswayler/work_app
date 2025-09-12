import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:family_bottom_sheet/family_bottom_sheet.dart';

import '../../models/job_application.dart';
import 'application_tracking_page.dart'; // TrackingPage

class ApplicationDetailsPage extends StatelessWidget {
  final JobApplication app;
  const ApplicationDetailsPage({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final theme       = Theme.of(context);
    final textTheme   = theme.textTheme;
    final cs          = theme.colorScheme;
    final screenH     = MediaQuery.of(context).size.height;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: screenH * 0.90),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Application Details',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: cs.onSurfaceVariant),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Title + company
              Text(
                app.title,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                app.company,
                style: textTheme.titleMedium?.copyWith(color: cs.primary),
              ),

              const SizedBox(height: 20),
              Divider(color: cs.outlineVariant),
              const SizedBox(height: 20),

              _DetailRow(
                label: 'Status',
                value: app.status,
                icon: Icons.verified_rounded,
                color: cs.primary,
              ),
              _DetailRow(
                label: 'Applied on',
                value: DateFormat.yMMMMd().format(app.appliedDate),
                icon: Icons.calendar_today_rounded,
                color: cs.primary,
              ),
              _DetailRow(
                label: 'Location',
                value: app.location,
                icon: Icons.location_on,
                color: cs.primary,
              ),
              _DetailRow(
                label: 'Salary',
                value: app.salary > 0
                    ? '\$${app.salary.toStringAsFixed(0)}'
                    : 'Not disclosed',
                icon: Icons.attach_money,
                color: cs.primary,
              ),

              const SizedBox(height: 24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cs.primary,
                        side: BorderSide(color: cs.primary),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        FamilyModalSheet.of(context).pushPage(
                          TrackingPage(app: app),
                        );
                      },
                      icon: const Icon(Icons.track_changes_rounded),
                      label: const Text('Track Job'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    )),
                const SizedBox(height: 2),
                Text(value,
                    style: textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
