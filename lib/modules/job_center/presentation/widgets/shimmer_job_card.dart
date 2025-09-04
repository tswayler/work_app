import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerJobCard extends StatelessWidget {
  const ShimmerJobCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurface.withOpacity(0.1);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Shimmer.fromColors(
        baseColor: color,
        highlightColor: Colors.grey.shade300,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 20, width: 200, color: Colors.white),
            const SizedBox(height: 8),
            Container(height: 16, width: 120, color: Colors.white),
            const SizedBox(height: 8),
            Container(height: 14, width: 150, color: Colors.white),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.white),
                const SizedBox(width: 4),
                Container(height: 14, width: 80, color: Colors.white),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(3, (_) => Container(
                height: 20,
                width: 60,
                color: Colors.white,
              )),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(height: 20, width: 80, color: Colors.white),
                const Icon(Icons.bookmark_border, color: Colors.white),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
