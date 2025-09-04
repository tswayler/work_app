// timesheet_card.dart
import 'package:flutter/material.dart';

class TimesheetCard extends StatelessWidget {
  final Map<String, String> data;

  const TimesheetCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isApproved = data['status']?.toLowerCase() == 'approved';
    final Color statusColor = isApproved ? Colors.green : Colors.orange;
    final IconData statusIcon = isApproved ? Icons.check_circle : Icons.hourglass_empty;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data['jobTitle'] ?? '',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildDetailRow(context, 'Month:', data['month'] ?? ''),
            _buildDetailRow(context, 'Year:', data['year'] ?? ''),
            _buildDetailRow(context, 'Days at Post:', data['daysAtPost'] ?? ''),
            _buildDetailRow(context, 'Days Absent:', data['daysAbsent'] ?? ''),
            _buildDetailRow(context, 'Punctuality:', data['punctuality'] ?? ''),
            _buildDetailRow(context, 'Attitude:', data['attitude'] ?? ''),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Status:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Icon(statusIcon, color: statusColor),
                    const SizedBox(width: 8),
                    Text(
                      data['status'] ?? '',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color?.withOpacity(0.7)),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
