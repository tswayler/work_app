// lib/modules/job_center/presentation/widgets/suggested_categories_section.dart
import 'package:flutter/material.dart';

class SuggestedCategoriesSection extends StatelessWidget {
  final List<String> categories;
  final void Function(String category) onCategoryTap;

  const SuggestedCategoriesSection({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            "Suggested Categories",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: categories.map((category) {
            return ActionChip(
              label: Text(category),
              onPressed: () => onCategoryTap(category),
              backgroundColor: cs.primary.withOpacity(0.1),
              labelStyle: TextStyle(color: cs.primary),
              shape: StadiumBorder(
                side: BorderSide(color: cs.primary),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
