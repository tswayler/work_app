import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';

class CompanyLogoSection extends StatelessWidget {
  final String companyName;
  final String logoUrl;
  final bool isLoading;

  const CompanyLogoSection({
    super.key,
    required this.companyName,
    required this.logoUrl,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: theme.dividerColor,
        highlightColor: theme.cardColor,
        child: Row(
          children: [
            const CircleAvatar(radius: 28, backgroundColor: Colors.white),
            const SizedBox(width: 12),
            Container(width: 100, height: 20, color: Colors.white),
          ],
        ),
      );
    }

    // Only provide an image provider if logoUrl looks valid
    ImageProvider? provider;
    final url = logoUrl.trim();
    if (url.isNotEmpty && (url.startsWith('http://') || url.startsWith('https://'))) {
      provider = NetworkImage(url);
    }

    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: cs.surfaceContainerHighest,
          backgroundImage: provider, // ✅ no onBackgroundImageError when null
          child: provider == null
              ? Icon(Icons.business, color: cs.primary)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            companyName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}


class JobTitleSection extends StatelessWidget {
  final String title;
  final bool isLoading;

  const JobTitleSection({
    super.key,
    required this.title,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: theme.dividerColor,
        highlightColor: theme.cardColor,
        child: Container(width: 200, height: 24, color: Colors.white),
      );
    }

    return Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: cs.onSurface,
      ),
    );
  }
}

class JobLocationAndMetaSection extends StatelessWidget {
  final String continent;
  final String country;
  final String category;
  final String published;
  final bool isLoading;

  const JobLocationAndMetaSection({
    super.key,
    required this.continent,
    required this.country,
    required this.category,
    required this.published,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: theme.dividerColor,
        highlightColor: theme.cardColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 180, height: 16, color: Colors.white),
            const SizedBox(height: 12),
            Container(width: 260, height: 16, color: Colors.white),
          ],
        ),
      );
    }

    // First line (location) never overflows.
    final location = [continent, country]
        .where((e) => e.trim().isNotEmpty)
        .join(' • ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.mapPin, size: 18, color: cs.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                location.isEmpty ? 'Location: —' : location,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.bodyMedium?.copyWith(color: cs.onSurface),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Second line uses Wrap so it won't overflow horizontally.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _MetaChip(
              icon: LucideIcons.folder,
              label: category.isEmpty ? 'Uncategorized' : category,
            ),
            _MetaChip(
              icon: LucideIcons.clock,
              label: 'Posted $published',
            ),
          ],
        ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: cs.primary),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.labelMedium?.copyWith(color: cs.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class EligibilitySection extends StatelessWidget {
  final String ageRange;
  final bool isLoading;

  const EligibilitySection({
    super.key,
    required this.ageRange,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: theme.dividerColor,
        highlightColor: theme.cardColor,
        child: Row(
          children: [
            const CircleAvatar(radius: 12, backgroundColor: Colors.white),
            const SizedBox(width: 10),
            Container(width: 100, height: 20, color: Colors.white),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.badgeCheck, size: 20, color: cs.primary),
            const SizedBox(width: 6),
            Text(
              'Eligibility Requirements',
              style: tt.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              label: Text('Age: $ageRange'),
              backgroundColor: cs.primaryContainer.withOpacity(0.35),
              labelStyle: tt.labelLarge?.copyWith(color: cs.onPrimaryContainer),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              side: BorderSide(color: cs.outlineVariant),
            ),
          ],
        ),
      ],
    );
  }
}

class SummarySection extends StatelessWidget {
  final String summary;
  final bool isLoading;

  const SummarySection({
    super.key,
    required this.summary,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: theme.dividerColor,
        highlightColor: theme.cardColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 140, height: 20, color: Colors.white),
            const SizedBox(height: 10),
            Container(width: double.infinity, height: 14, color: Colors.white),
            const SizedBox(height: 6),
            Container(width: double.infinity, height: 14, color: Colors.white),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.fileText, size: 20, color: cs.primary),
            const SizedBox(width: 6),
            Text(
              'Summary Description',
              style: tt.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          summary,
          style: tt.bodyMedium?.copyWith(color: cs.onSurface),
        ),
      ],
    );
  }
}
