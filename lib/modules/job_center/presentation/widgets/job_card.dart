import 'package:flutter/material.dart';
import 'package:diagonal_decoration/diagonal_decoration.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart'; // ✅ Added
import 'package:work_app/modules/job_center/presentation/widgets/job_expired_dialog.dart';


class JobCard extends StatelessWidget {
  final String jobId;
  final String jobTitle;
  final String companyName;
  final String location;
  final double salary;
  final List<String> highlights;
  final String jobDescription;
  final List<String> benefits;
  final List<String> requirements;
  final DateTime datePosted;
  final DateTime expirationDate;
  final VoidCallback onSave;
  final bool isSaved;
  final VoidCallback onTap;
  final bool isLoading; // ✅ Added

  const JobCard({
    super.key,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.salary,
    required this.highlights,
    required this.jobDescription,
    required this.benefits,
    required this.requirements,
    required this.datePosted,
    required this.expirationDate,
    required this.onSave,
    required this.isSaved,
    required this.onTap,
    this.isLoading = false, // ✅ Default false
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

    Widget buildShimmer({required double height, required double width}) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      );
    }

    return InkWell(
      onTap: () {
        if (!isLoading) {
          isExpired() ? showExpiredDialog(context) : onTap();
        }
      },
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
          child: isLoading
              ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildShimmer(height: 20, width: 180),
              const SizedBox(height: 8),
              buildShimmer(height: 16, width: 120),
              const SizedBox(height: 8),
              buildShimmer(height: 14, width: 100),
              const SizedBox(height: 8),
              buildShimmer(height: 14, width: 160),
              const SizedBox(height: 12),
              buildShimmer(height: 14, width: 140),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(3, (index) {
                  return buildShimmer(height: 20, width: 60);
                }),
              ),
              const SizedBox(height: 12),
              buildShimmer(height: 30, width: double.infinity),
            ],
          )
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                    "\$${salary.toStringAsFixed(0)}",
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                companyName,
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Posted: ${formatRelativeTime(datePosted)}",
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.grey, size: 16),
                  const SizedBox(width: 4),
                  Text(location,
                      style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                "Job ID: $jobId",
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 12),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  isExpired()
                      ? Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.red.shade700),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 16, color: Colors.red),
                        const SizedBox(width: 4),
                        const Text(
                          "Expired",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  )
                      : Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.green.shade700),
                    ),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.zap,
                            size: 16, color: Colors.green),
                        const SizedBox(width: 4),
                        const Text(
                          "Easy Apply",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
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
