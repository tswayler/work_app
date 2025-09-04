import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class JobCard extends StatelessWidget {
  final String jobId;
  final String jobTitle;
  final String companyName;
  final String location;
  final String salary;
  final String category;
  final String ageRange;
  final String summary;
  final DateTime datePosted;
  final DateTime expirationDate;
  final VoidCallback onSave;
  final bool isSaved;
  final VoidCallback onTap;
  final bool isLoading;
  final String logoUrl;

  const JobCard({
    super.key,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.salary,
    required this.category,
    required this.ageRange,
    required this.summary,
    required this.datePosted,
    required this.expirationDate,
    required this.onSave,
    required this.isSaved,
    required this.onTap,
    this.isLoading = false,
    required this.logoUrl,
  });

  String getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${(diff.inDays / 7).floor()} weeks ago';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      elevation: 0,
      color: cs.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: isLoading
            ? _buildLoadingPlaceholder(theme)
            : _buildContent(context, theme),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ThemeData theme) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    final titleColor = isDark ? cs.onSurface : cs.primary;
    final muted = cs.onSurface.withOpacity(0.65);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Text(
          jobTitle,
          style: tt.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 6),

        // Company
        Text(
          companyName,
          style: tt.bodyMedium?.copyWith(color: cs.onSurface.withOpacity(0.85)),
        ),
        const SizedBox(height: 8),

        // Location
        Row(
          children: [
            Icon(Icons.public, size: 16, color: muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                location,
                style: tt.bodyMedium?.copyWith(color: muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Category + Published
        Text(
          'Category: $category • Published: ${getRelativeTime(datePosted)}',
          style: tt.bodySmall?.copyWith(color: muted),
        ),

        const Divider(height: 24),

        // Eligibility
        Text(
          'Eligibility Requirements',
          style: tt.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Chip(
          label: Text(
            ageRange,
            style: tt.labelSmall?.copyWith(color: cs.onError),
          ),
          backgroundColor: cs.error,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          side: BorderSide(color: cs.error.withOpacity(0.6)),
        ),

        const Divider(height: 28),

        // Summary
        Text(
          'Summary Description',
          style: tt.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          summary.length > 140 ? '${summary.substring(0, 140)}...' : summary,
          style: tt.bodyMedium?.copyWith(color: cs.onSurface.withOpacity(0.9)),
        ),
        if (summary.length > 140)
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: isDark ? cs.onSurface : cs.primary,
              padding: EdgeInsets.zero,
            ),
            child: const Text('Read more'),
          ),

        const SizedBox(height: 16),

        // CTA
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Apply'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLoadingPlaceholder(ThemeData theme) {
    final cs = theme.colorScheme;
    return Shimmer.fromColors(
      baseColor: cs.outlineVariant.withOpacity(0.30),
      highlightColor: cs.outlineVariant.withOpacity(0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 20, width: 200, color: cs.surface),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(height: 16, width: 16, color: cs.surface),
              const SizedBox(width: 8),
              Container(height: 14, width: 120, color: cs.surface),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 14, width: 200, color: cs.surface),
          const SizedBox(height: 20),
          Container(height: 16, width: 180, color: cs.surface),
          const SizedBox(height: 8),
          Container(height: 24, width: 110, color: cs.surface),
          const SizedBox(height: 24),
          Container(height: 16, width: 200, color: cs.surface),
          const SizedBox(height: 8),
          Container(height: 12, width: double.infinity, color: cs.surface),
          const SizedBox(height: 6),
          Container(height: 12, width: double.infinity, color: cs.surface),
          const SizedBox(height: 6),
          Container(height: 12, width: 220, color: cs.surface),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: Container(height: 40, width: 110, color: cs.surface),
          ),
        ],
      ),
    );
  }
}
