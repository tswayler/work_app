import 'package:flutter/material.dart';
import 'package:diagonal_decoration/diagonal_decoration.dart';

class JobMatchCard extends StatelessWidget {
  final String jobTitle;
  final String companyName;
  final String location;
  final double salary;

  const JobMatchCard({
    super.key,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.salary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLightMode = theme.brightness == Brightness.light;

    return Container(
      width: 200,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: DiagonalDecoration(
        lineColor: colorScheme.primary.withOpacity(0.1),
        backgroundColor: isLightMode ? theme.cardColor : colorScheme.surface,
        radius: const Radius.circular(12),
        lineWidth: 1.5,
        distanceBetweenLines: 4,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Job Title
            Text(
              jobTitle,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isLightMode ? textTheme.headlineSmall?.color : Colors.white,
              ),
            ),
            const SizedBox(height: 8),

            // Company Name
            Text(
              companyName,
              style: textTheme.titleMedium?.copyWith(
                color: isLightMode ? Colors.black54 : Colors.white60,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),

            // Location
            Row(
              children: [
                Icon(Icons.location_on, color: colorScheme.secondary, size: 14),
                const SizedBox(width: 4),
                Text(
                  location,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 14, color: colorScheme.onSurface),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Salary
            Row(
              children: [
                Icon(Icons.attach_money, color: colorScheme.secondary, size: 14),
                const SizedBox(width: 4),
                Text(
                  'GHS ${salary.toStringAsFixed(2)}',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isLightMode ? textTheme.bodyMedium?.color : Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
