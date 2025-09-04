import 'package:flutter/material.dart';
import 'package:diagonal_decoration/diagonal_decoration.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EducationCard extends StatelessWidget {
  final String institutionName;
  final String degree;
  final String location;
  final String startDate;
  final String? endDate;
  final VoidCallback? onEditPressed;
  final VoidCallback? onDeletePressed;

  const EducationCard({
    super.key,
    required this.institutionName,
    required this.degree,
    required this.location,
    required this.startDate,
    this.endDate,
    this.onEditPressed,
    this.onDeletePressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: DiagonalDecoration(
        backgroundColor: theme.cardColor, // Same background color as JobCard
        lineColor: const Color(0xFF388E3C).withOpacity(0.1), // Matching green tone
        radius: const Radius.circular(12), // Rounded corners
        lineWidth: 1.5, // Diagonal line thickness
        distanceBetweenLines: 6, // Spacing between diagonal lines
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Institution Name
                Text(
                  institutionName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                // Degree
                Text(
                  degree,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(height: 8),
                // Location
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(location),
                  ],
                ),
                const SizedBox(height: 8),
                // Dates
                Text(
                  '$startDate - ${endDate ?? "Present"}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            // Action Icons (Edit and Delete)
            Positioned(
              top: 0,
              right: 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.pencil, color: Colors.teal, size: 18),
                    onPressed: onEditPressed,
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.trash, color: Colors.red, size: 18),
                    onPressed: onDeletePressed,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
