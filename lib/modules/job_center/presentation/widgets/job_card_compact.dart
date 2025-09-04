import 'package:flutter/material.dart';
import 'package:diagonal_decoration/diagonal_decoration.dart';

class JobCardCompact extends StatelessWidget {
  final String jobId;
  final String jobTitle;
  final String companyName;
  final String location;
  final String salary;
  final List<String> highlights;
  final DateTime datePosted;
  final DateTime expirationDate;

  const JobCardCompact({
    super.key,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.salary,
    required this.highlights,
    required this.datePosted,
    required this.expirationDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    bool isExpired() => expirationDate.isBefore(DateTime.now());

    String formatRelativeTime(DateTime date) {
      final now = DateTime.now();
      final difference = now.difference(date);
      if (difference.inDays == 0) return "Today";
      if (difference.inDays == 1) return "Yesterday";
      if (difference.inDays < 7) return "${difference.inDays} days ago";
      return "${(difference.inDays / 7).floor()} weeks ago";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: DiagonalDecoration(
        lineColor: colorScheme.primary.withOpacity(0.1),
        backgroundColor: theme.cardColor,
        radius: const Radius.circular(12),
        lineWidth: 1.5,
        distanceBetweenLines: 4,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Job title and salary
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  jobTitle,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                salary,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Company name
          Text(
            companyName,
            style: textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),

          // Posted date
          Text(
            "Posted: ${formatRelativeTime(datePosted)}",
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
            children: highlights.map((highlight) {
              return Container(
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
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // Expired / Active tag
          Align(
            alignment: Alignment.centerRight,
            child: isExpired()
                ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.red.shade700),
              ),
              child: const Text(
                "Expired",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            )
                : Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.green.shade700),
              ),
              child: const Text(
                "Open to Apply",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
