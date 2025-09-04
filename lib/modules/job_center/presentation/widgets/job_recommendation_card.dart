import 'package:flutter/material.dart';
import 'package:diagonal_decoration/diagonal_decoration.dart';
import '../../models/job_model.dart';

class JobRecommendationCard extends StatelessWidget {
  final Job job;
  final VoidCallback onSave; // Callback for save action
  final VoidCallback onTap; // Callback for tap action
  final bool isSaved; // Tracks save state

  const JobRecommendationCard({
    super.key,
    required this.job,
    required this.onSave,
    required this.onTap,
    required this.isSaved,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Helper to format relative time
    String formatRelativeTime(DateTime date) {
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) return "Today";
      if (difference.inDays == 1) return "Yesterday";
      if (difference.inDays < 7) return "${difference.inDays} days ago";
      return "${(difference.inDays / 7).floor()} weeks ago";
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
              // Job title and salary
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      job.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    job.salary as String, // ✅ Updated to salary
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Company name
              Text(
                job.companyName,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 8),
              // Posted date
              Text(
                "Posted: ${formatRelativeTime(job.datePosted)}",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 8),
              // Location
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.grey, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    job.location,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Job highlights
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: job.highlights.map((highlight) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: colorScheme.primary),
                    ),
                    child: Text(
                      highlight,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              // Save icon
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: onSave,
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: isSaved ? colorScheme.primary : colorScheme.onSurface,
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
