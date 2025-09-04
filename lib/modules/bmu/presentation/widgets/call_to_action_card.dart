import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class JobsCallToActionCard extends StatelessWidget {
  final int availableJobs;
  final VoidCallback onTap;

  const JobsCallToActionCard({
    super.key,
    required this.availableJobs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.grey[800],
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: const Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jobs Available',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  '3915',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            Spacer(),
            Icon(
              LucideIcons.chevronRight,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
