import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/location_data.dart';
import '../../providers/location_provider.dart';


class LocationBottomSheet extends ConsumerWidget {
  final ScrollController scrollController;

  const LocationBottomSheet({
    super.key,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = ref.watch(locationSearchProvider);
    final filteredLocations = _filterLocations(locations, searchQuery);

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final accentColor = Theme.of(context).colorScheme.primary;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.85,
      minChildSize: 0.5,
      builder: (context, sheetController) {
        return Container(
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.grey[800] : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // 🔹 HEADER
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Location',
                      style: TextStyle(
                        color: isDarkMode ? Colors.white : Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: isDarkMode ? Colors.white : Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // 🔹 SEARCH BAR (Custom Style)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search district or region',
                    prefixIcon: Icon(Icons.search, color: isDarkMode ? Colors.white54 : Colors.grey),
                    filled: true,
                    fillColor: isDarkMode ? Colors.grey[700] : Colors.grey.shade200,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    ref.read(locationSearchProvider.notifier).state = value.trim();
                  },
                ),
              ),

              // 🔹 BODY
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredLocations.entries.length,
                  itemBuilder: (context, index) {
                    final entry = filteredLocations.entries.elementAt(index);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isDarkMode ? Colors.teal.shade300 : Colors.teal.shade100,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          title: Text(
                            entry.key,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Colors.black,
                            ),
                          ),
                          children: entry.value.map((district) {
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  ref.read(locationProvider.notifier).selectLocation(district);
                                  ref.read(locationSearchProvider.notifier).state = '';
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  child: Text(
                                    district,
                                    style: TextStyle(
                                      color: isDarkMode ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Map<String, List<String>> _filterLocations(Map<String, List<String>> full, String query) {
    if (query.isEmpty) return full;

    final lowerQuery = query.toLowerCase();
    final filtered = <String, List<String>>{};

    for (final entry in full.entries) {
      final region = entry.key;
      final matches = entry.value.where((district) => district.toLowerCase().contains(lowerQuery)).toList();

      if (region.toLowerCase().contains(lowerQuery) || matches.isNotEmpty) {
        filtered[region] = matches.isEmpty && region.toLowerCase().contains(lowerQuery)
            ? entry.value
            : matches;
      }
    }

    return filtered;
  }
}
