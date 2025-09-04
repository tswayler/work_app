import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../job_categories/category_provider.dart';
import '../../providers/location_provider.dart';
import 'location_bottom_sheet.dart';

// adjust this import to your custom theme directory

class FilterBottomSheet extends ConsumerStatefulWidget {
  final Function(Map<String, dynamic>) onApply;
  final ScrollController scrollController;

  const FilterBottomSheet({
    required this.onApply,
    required this.scrollController,
    super.key,
  });

  @override
  _FilterBottomSheetState createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends ConsumerState<FilterBottomSheet> {
  String selectedCategory = "All";
  String selectedEmploymentType = "Full Time";
  RangeValues salaryRange = const RangeValues(0, 10000);

  final List<String> employmentTypes = [
    "Full Time",
    "Part Time",
    "Internship",
    "Contract",
    "Freelance",
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final categories = ref.watch(categoryProvider);
    final selectedLocation = ref.watch(locationProvider) ?? "Select Location";

    final allCategories = [
      if (!categories.any((c) => c.name == "All"))
        JobCategory(name: "All", icon: LucideIcons.briefcase),
      ...categories,
    ];

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          _buildHeader(theme), // Header
          Divider(height: 1, color: colorScheme.outline.withOpacity(0.2)),
          _buildBody(theme),   // Body
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), // Adjusted padding for better placement
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: colorScheme.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                widget.onApply({
                  "category": selectedCategory,
                  "employmentType": selectedEmploymentType,
                  "location": selectedLocation,
                  "minSalary": salaryRange.start,
                  "maxSalary": salaryRange.end,
                });
                Navigator.pop(context);
              },
              child: Text("Apply", style: textTheme.labelLarge?.copyWith(color: colorScheme.primary)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Filter Jobs",
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onPrimary, // Ensuring it uses the right color
            ),
          ),
          IconButton(
            icon: const Icon(LucideIcons.x),
            color: colorScheme.onPrimary,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    final categories = ref.watch(categoryProvider);
    final selectedLocation = ref.watch(locationProvider) ?? "Select Location";

    final allCategories = [
      if (!categories.any((c) => c.name == "All"))
        JobCategory(name: "All", icon: LucideIcons.briefcase),
      ...categories,
    ];

    return Expanded(
      child: ListView(
        padding: const EdgeInsets.all(16),
        controller: widget.scrollController,
        children: [
          _buildCard(
            theme,
            title: "Job Category",
            content: _buildDropdown<String>(
              theme,
              value: selectedCategory,
              items: allCategories.map((c) => DropdownMenuItem(
                value: c.name,
                child: Row(
                  children: [
                    Icon(c.icon, size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(c.name),
                  ],
                ),
              )).toList(),
              onChanged: (val) => setState(() => selectedCategory = val!),
            ),
          ),
          const SizedBox(height: 16),
          _buildCard(
            theme,
            title: "Employment Type",
            content: _buildDropdown<String>(
              theme,
              value: selectedEmploymentType,
              items: employmentTypes.map((type) => DropdownMenuItem(
                value: type,
                child: Text(type),
              )).toList(),
              onChanged: (val) => setState(() => selectedEmploymentType = val!),
            ),
          ),
          const SizedBox(height: 16),
          _buildCard(
            theme,
            title: "Salary Range",
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("GHS ${salaryRange.start.round()} - GHS ${salaryRange.end.round()}"),
                RangeSlider(
                  values: salaryRange,
                  min: 0,
                  max: 10000,
                  divisions: 100,
                  onChanged: (val) => setState(() => salaryRange = val),
                  activeColor: theme.colorScheme.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildCard(
            theme,
            title: "Location",
            content: GestureDetector(
              onTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (_) => LocationBottomSheet(
                  scrollController: widget.scrollController,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.primary.withOpacity(0.4)),
                  borderRadius: BorderRadius.circular(12),
                  color: theme.colorScheme.primary.withOpacity(0.05),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(selectedLocation, style: TextStyle(color: theme.colorScheme.primary)),
                    Icon(Icons.arrow_drop_down, color: theme.colorScheme.primary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>(
      ThemeData theme, {
        required T value,
        required List<DropdownMenuItem<T>> items,
        required ValueChanged<T?> onChanged,
      }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(12),
        color: theme.colorScheme.primary.withOpacity(0.05),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          icon: Icon(Icons.arrow_drop_down, color: theme.colorScheme.primary),
          isExpanded: true,
          dropdownColor: theme.colorScheme.surface,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
        ),
      ),
    );
  }

  Widget _buildCard(ThemeData theme, {required String title, required Widget content}) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.3)),
      ),
      elevation: 0,
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            content,
          ],
        ),
      ),
    );
  }
}
