import 'package:flutter/material.dart';
import 'package:diagonal_decoration/diagonal_decoration.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class JobApplicationCard extends StatelessWidget {
  final String jobTitle;
  final String companyName;
  final String location;
  final String applicationStatus;
  final DateTime applicationDate;
  final List<String> jobHighlights;
  final double salary;  // changed here
  final VoidCallback onTap;

  const JobApplicationCard({
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.applicationStatus,
    required this.applicationDate,
    required this.jobHighlights,
    required this.salary,  // changed here
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    String formatRelativeTime(DateTime date) {
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return "Today";
      } else if (difference.inDays == 1) {
        return "Yesterday";
      } else if (difference.inDays < 7) {
        return "${difference.inDays} days ago";
      } else {
        return "${(difference.inDays / 7).floor()} weeks ago";
      }
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: DiagonalDecoration(
          lineColor: colorScheme.primary.withOpacity(0.1),
          backgroundColor: theme.cardColor,
          radius: const Radius.circular(12),
          lineWidth: 1.5,
          distanceBetweenLines: 4,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    jobTitle,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    salary > 0 ? '\$${salary.toStringAsFixed(0)}' : "Not disclosed",
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              // ... rest of the widget remains unchanged

              const SizedBox(height: 8),
              // Company name
              Text(
                companyName,
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 8),
              // Application date
              Text(
                "Applied: ${formatRelativeTime(applicationDate)}",
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 8),
              // Location
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.grey, size: 16),
                  const SizedBox(width: 4),
                  Text(location, style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface)),
                ],
              ),
              const SizedBox(height: 12),
              // Job highlights
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: jobHighlights.isNotEmpty
                    ? jobHighlights
                    .map((highlight) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: colorScheme.primary),
                  ),
                  child: Text(
                    highlight,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ))
                    .toList()
                    : [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: colorScheme.primary),
                    ),
                    child: Text(
                      "No highlights available",
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 12),
              // Application status
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: applicationStatus == "Pending"
                          ? Colors.orange.shade100
                          : applicationStatus == "Approved"
                          ? Colors.red.shade100
                          : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: applicationStatus == "Pending"
                            ? Colors.orange.shade700
                            : applicationStatus == "Approved"
                            ? Colors.red.shade700
                            : Colors.green.shade700,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          applicationStatus == "Pending"
                              ? LucideIcons.clock
                              : applicationStatus == "Approved"
                              ? LucideIcons.circleMinus
                              : LucideIcons.circleCheck,
                          size: 16,
                          color: applicationStatus == "Pending"
                              ? Colors.orange.shade700
                              : applicationStatus == "Approved"
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          applicationStatus,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: applicationStatus == "Pending"
                                ? Colors.orange.shade700
                                : applicationStatus == "Approved"
                                ? Colors.red.shade700
                                : Colors.green.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
