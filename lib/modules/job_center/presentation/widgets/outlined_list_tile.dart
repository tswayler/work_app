import 'package:flutter/material.dart';

Widget outlinedListTile({
  required IconData icon,
  required Color color,
  required String title,
  required String subtitle,
  VoidCallback? onTap,
}) {
  return Builder(
    builder: (context) {
      final colorScheme = Theme.of(context).colorScheme;
      final isDark = Theme.of(context).brightness == Brightness.dark;

      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.surface, // adapts to light/dark mode
          border: Border.all(color: colorScheme.primary.withOpacity(0.3), width: 1.5),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isDark
              ? []
              : [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ListTile(
          leading: Icon(icon, color: color, size: 28),
          title: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          trailing: onTap != null
              ? Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.outline)
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          onTap: onTap,
        ),
      );
    },
  );
}
