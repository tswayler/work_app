import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';

class QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const QuickActionCard({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // Matches your original width math for a 2-column Wrap
    final cardWidth = MediaQuery.of(context).size.width / 2 - 22;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardWidth,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: isDark
                  ? colorScheme.primary.withOpacity(0.15)
                  : const Color(0xFFFFF8AF),
              child: Icon(icon, color: colorScheme.primary, size: 24),
            ),
            const SizedBox(height: 8),
            AutoSizeText(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              minFontSize: 10,
            ),
          ],
        ),
      ),
    );
  }
}
