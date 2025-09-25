import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/work_abroad_filter_provider.dart';

class WorkAbroadFilterSheet extends ConsumerWidget {
  final List<String> categories;
  final List<String> countries;
  final List<String> continents;

  const WorkAbroadFilterSheet({
    super.key,
    required this.categories,
    required this.countries,
    required this.continents,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(workAbroadFilterProvider);
    final notifier = ref.read(workAbroadFilterProvider.notifier);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Filter Jobs",
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),

            const SizedBox(height: 16),

            // Categories
            Text("Categories", style: theme.textTheme.bodyMedium),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((c) {
                final selected = filter.categories.contains(c);
                return FilterChip(
                  label: Text(c),
                  selected: selected,
                  onSelected: (_) => notifier.toggleCategory(c),
                  selectedColor: cs.primary.withOpacity(0.2),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Country
            DropdownButtonFormField<String>(
              value: filter.country,
              decoration: const InputDecoration(labelText: "Country"),
              items: countries
                  .map((c) =>
                  DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: notifier.setCountry,
            ),

            const SizedBox(height: 16),

            // Continent
            DropdownButtonFormField<String>(
              value: filter.continent,
              decoration: const InputDecoration(labelText: "Continent"),
              items: continents
                  .map((c) =>
                  DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: notifier.setContinent,
            ),

            const SizedBox(height: 16),

            // Date posted
            Text("Date Posted", style: theme.textTheme.bodyMedium),
            Wrap(
              spacing: 8,
              children: ["24h", "7d", "30d"].map((r) {
                final selected = filter.dateRange == r;
                return ChoiceChip(
                  label: Text(r),
                  selected: selected,
                  onSelected: (_) => notifier.setDateRange(r),
                  selectedColor: cs.primary.withOpacity(0.2),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: notifier.reset,
                  child: const Text("Reset"),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Apply Filters"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
