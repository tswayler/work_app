import 'package:flutter/material.dart';
import 'package:diagonal_decoration/diagonal_decoration.dart';
import 'package:go_router/go_router.dart'; // ✅ for navigation
import '../../models/job_model.dart';

class JobRecommendationCard extends StatelessWidget {
  final Job job;
  final VoidCallback onSave;
  final bool isSaved;

  const JobRecommendationCard({
    super.key,
    required this.job,
    required this.onSave,
    required this.isSaved,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    // 🔹 Format relative time
    String formatRelativeTime(DateTime date) {
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inDays == 0) return "Today";
      if (diff.inDays == 1) return "Yesterday";
      if (diff.inDays < 7) return "${diff.inDays} days ago";
      return "${(diff.inDays / 7).floor()} weeks ago";
    }

    // 🔹 Format salary
    final salaryText =
    job.salary > 0 ? "GHS ${job.salary.toStringAsFixed(2)}" : "Not specified";

    return InkWell(
      onTap: () {
        // ✅ Navigate to Job Description screen
        context.push(
          '/jobcenter/job/${job.id}',
          extra: job, // pass the whole job object if needed
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: DiagonalDecoration(
          lineColor: cs.primary.withOpacity(0.08),
          backgroundColor: theme.cardTheme.color ?? theme.cardColor,
          radius: const Radius.circular(12),
          lineWidth: 1.5,
          distanceBetweenLines: 4,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Title + Salary
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      job.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    salaryText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // 🔹 Company
              Text(
                job.companyName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 8),

              // 🔹 Posted Date
              Text(
                "Posted: ${formatRelativeTime(job.datePosted)}",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurface.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 8),

              // 🔹 Location
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    job.location,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 🔹 Highlights
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: job.highlights.map((highlight) {
                  return Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: cs.primary, width: 0.8),
                    ),
                    child: Text(
                      highlight,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: cs.onSurface,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              // 🔹 Save Icon
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: onSave,
                  icon: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: isSaved ? cs.primary : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
