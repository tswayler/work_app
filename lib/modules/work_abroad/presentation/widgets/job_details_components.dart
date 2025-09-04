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

    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: theme.dividerColor.withOpacity(0.4),
          backgroundImage: NetworkImage(logoUrl),
          onBackgroundImageError: (_, __) {},
          child: logoUrl.isEmpty
              ? Icon(Icons.business, color: theme.iconTheme.color)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            companyName,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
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

    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: theme.dividerColor,
        highlightColor: theme.cardColor,
        child: Container(width: 200, height: 24, color: Colors.white),
      );
    }

    return Text(
      title,
      style: theme.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.onSurface,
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

    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: theme.dividerColor,
        highlightColor: theme.cardColor,
        child: Column(
          children: [
            Container(width: 140, height: 16, color: Colors.white),
            const SizedBox(height: 12),
            Container(width: 220, height: 16, color: Colors.white),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(LucideIcons.mapPin, size: 18, color: Colors.red),
            const SizedBox(width: 6),
            Text(
              '$continent | $country',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(LucideIcons.folder, size: 16, color: Colors.grey),
            const SizedBox(width: 6),
            Text(
              'Category: $category',
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
            const SizedBox(width: 16),
            const Icon(LucideIcons.clock, size: 16, color: Colors.grey),
            const SizedBox(width: 4),
            Text(
              published,
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      ],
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

    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: theme.dividerColor,
        highlightColor: theme.cardColor,
        child: Row(
          children: [
            const Icon(LucideIcons.badgeCheck, size: 20, color: Colors.red),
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
            const Icon(LucideIcons.badgeCheck, size: 20, color: Colors.red),
            const SizedBox(width: 6),
            Text(
              'Eligibility Requirements',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Chip(
          label: Text(ageRange),
          backgroundColor: Colors.red.shade100,
          labelStyle: const TextStyle(color: Colors.red),
          padding: const EdgeInsets.symmetric(horizontal: 12),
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

    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: theme.dividerColor,
        highlightColor: theme.cardColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 120, height: 20, color: Colors.white),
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
            const Icon(LucideIcons.fileText, size: 20, color: Colors.black54),
            const SizedBox(width: 6),
            Text(
              'Summary Description',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          summary,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
        ),
      ],
    );
  }
}
