import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';

import '../job_categories/category_provider.dart';

class CategoryGrid extends ConsumerStatefulWidget {
  final String searchQuery;

  const CategoryGrid({super.key, required this.searchQuery});

  @override
  ConsumerState<CategoryGrid> createState() => _CategoryGridState();
}

class _CategoryGridState extends ConsumerState<CategoryGrid> {
  bool _expanded = false; // 👈 toggle see more/less

  static const int _cols = 4;
  static const double _gap = 12;
  static const double _radius = 10;
  static const int _defaultVisible = 8; // 👈 show 8 categories by default

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoryProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDarkMode = theme.brightness == Brightness.dark;

    // filter (case-insensitive)
    final q = widget.searchQuery.trim().toLowerCase();
    final allItems = q.isEmpty
        ? categories
        : categories.where((c) => c.name.toLowerCase().contains(q)).toList();

    // limit items unless expanded
    final items = _expanded
        ? allItems
        : allItems.take(_defaultVisible).toList();

    if (allItems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Center(
          child: Text(
            q.isEmpty
                ? "No categories available"
                : 'No results for "${widget.searchQuery}"',
            style: theme.textTheme.bodyMedium?.copyWith(color: cs.outline),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min, // ✅ safe under SliverToBoxAdapter
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Categories',
            style: theme.textTheme.headlineLarge?.copyWith(
              fontFamily: 'Cocogoose',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 10),

          LayoutBuilder(
            builder: (context, constraints) {
              final gridWidth = constraints.maxWidth;
              final totalGaps = _gap * (_cols - 1);
              final itemSize = (gridWidth - totalGaps) / _cols;

              final List<TrackSize> columnSizes =
              List.generate(_cols, (_) => 1.fr);

              return AnimationLimiter(
                child: LayoutGrid(
                  columnSizes: columnSizes,
                  rowSizes: List.generate(
                    (items.length / _cols).ceil(),
                        (_) => fixed(itemSize),
                  ),
                  rowGap: _gap,
                  columnGap: _gap,
                  children: [
                    for (int i = 0; i < items.length; i++)
                      AnimationConfiguration.staggeredGrid(
                        position: i,
                        duration: const Duration(milliseconds: 375),
                        columnCount: _cols,
                        child: GridPlacement(
                          columnStart: i % _cols,
                          rowStart: i ~/ _cols,
                          child: SlideAnimation(
                            verticalOffset: 50.0,
                            child: FadeInAnimation(
                              child: _CategoryTile(
                                size: itemSize,
                                isDarkMode: isDarkMode,
                                label: items[i].name,
                                icon: items[i].icon,
                                cs: cs,
                                textStyle: theme.textTheme.bodyMedium,
                                onTap: () => context.push(
                                  '/jobcenter/category/${Uri.encodeComponent(items[i].name)}',
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),

          // 👇 See More button
          if (allItems.length > _defaultVisible)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: TextButton(
                  onPressed: () {
                    setState(() => _expanded = !_expanded);
                  },
                  child: Text(
                    _expanded ? "See Less" : "See More",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final double size;
  final bool isDarkMode;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final ColorScheme cs;
  final TextStyle? textStyle;

  const _CategoryTile({
    required this.size,
    required this.isDarkMode,
    required this.label,
    required this.icon,
    required this.onTap,
    required this.cs,
    required this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = cs.outlineVariant.withOpacity(0.7);

    return Semantics(
      label: label,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(_CategoryGridState._radius),
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(_CategoryGridState._radius),
            border: Border.all(
              color: cs.outlineVariant.withOpacity(
                isDarkMode ? 0.14 : 0.18,
              ),
              width: 0.8,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: size * 0.25,
                color: isDarkMode ? Colors.white70 : cs.onSurfaceVariant,
              ),
              const SizedBox(height: 8),
              AutoSizeText(
                label,
                maxLines: 1,
                minFontSize: 10,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textStyle?.copyWith(
                  color: isDarkMode ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
