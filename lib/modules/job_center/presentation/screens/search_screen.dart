// lib/modules/job_center/presentation/screens/search_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

import '../../models/job_model.dart';
import '../../providers/job_provider.dart';
import '../../providers/recently_searched_provider.dart';
import '../../providers/suggested_categories_provider.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/job_card.dart';

// 🔹 Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// 🔹 Search results provider
final searchResultsProvider = StateProvider<List<Job>>((ref) => []);

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _updateSearchResults(WidgetRef ref, String query) {
    final jobState = ref.read(jobProvider);
    final allResults =
    jobState.jobs.values.expand((jobList) => jobList).toList();

    final results = allResults.where((job) {
      final queryLower = query.toLowerCase();
      return job.title.toLowerCase().contains(queryLower) ||
          job.companyName.toLowerCase().contains(queryLower) ||
          job.location.toLowerCase().contains(queryLower) ||
          job.salary.toString().toLowerCase().contains(queryLower);
    }).toList();

    ref.read(searchResultsProvider.notifier).state = results;
  }

  void _onSearchChanged(WidgetRef ref, String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(searchQueryProvider.notifier).state = query;
      if (query.trim().isEmpty) {
        ref.read(searchResultsProvider.notifier).state = [];
      } else {
        _updateSearchResults(ref, query);
      }
    });
  }

  void _onSearchConfirmed(BuildContext context, WidgetRef ref, String query) {
    ref.read(searchQueryProvider.notifier).state = query;
    if (query.trim().isNotEmpty) {
      _updateSearchResults(ref, query);
      ref.read(recentlySearchedProvider.notifier).addSearchTerm(query);
    }
    FocusScope.of(context).unfocus();
  }

  void _onFilterApply(
      BuildContext context, WidgetRef ref, Map<String, dynamic> filters) {
    final jobState = ref.read(jobProvider);
    final allResults =
    jobState.jobs.values.expand((jobList) => jobList).toList();

    final filteredResults = allResults.where((job) {
      if (filters['location'] != null && filters['location'].isNotEmpty) {
        return job.location
            .toLowerCase()
            .contains(filters['location'].toLowerCase());
      }
      return true;
    }).toList();

    ref.read(searchResultsProvider.notifier).state = filteredResults;
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(searchResultsProvider);
    final recentlySearched = ref.watch(recentlySearchedProvider);
    final suggestedCategories = ref.watch(suggestedCategoriesProvider);

    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.teal.shade800,
          elevation: 0,
          flexibleSpace: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 Back button
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.1),
                  ),
                  child: IconButton(
                    icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(height: 8),

                // 🔹 Search field
                TextField(
                  controller: _controller,
                  onChanged: (query) => _onSearchChanged(ref, query),
                  onSubmitted: (query) =>
                      _onSearchConfirmed(context, ref, query),
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 🔹 Clear button
                        if (searchQuery.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white70),
                            onPressed: () {
                              _controller.clear();
                              ref
                                  .read(searchQueryProvider.notifier)
                                  .state = '';
                              ref
                                  .read(searchResultsProvider.notifier)
                                  .state = [];
                            },
                          ),
                        // 🔹 Filter button
                        IconButton(
                          icon: const Icon(
                            LucideIcons.slidersHorizontal,
                            color: Colors.white70,
                          ),
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(16),
                                ),
                              ),
                              builder: (context) {
                                return FilterBottomSheet(
                                  onApply: (filters) =>
                                      _onFilterApply(context, ref, filters),
                                  scrollController: ScrollController(),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.3),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // 🔹 Body
      body: Column(
        children: [
          Divider(height: 1, thickness: 1, color: Colors.grey.shade300),

          // Recently searched section
          if (recentlySearched.isNotEmpty)
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recently Searched',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => ref
                        .read(recentlySearchedProvider.notifier)
                        .clearAll(),
                    child: const Text("Clear All"),
                  ),
                ],
              ),
            ),
          if (recentlySearched.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: recentlySearched.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ActionChip(
                      label: Text(
                        recentlySearched[index],
                        style:
                        TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                      onPressed: () {
                        final term = recentlySearched[index];
                        _controller.text = term;
                        _onSearchConfirmed(context, ref, term);
                      },
                      backgroundColor: Colors.grey[200],
                      shape: StadiumBorder(
                        side: BorderSide(
                            color: Colors.grey[300]!, width: 1.0),
                      ),
                    ),
                  );
                },
              ),
            ),

          Divider(height: 1, thickness: 1, color: Colors.grey.shade300),

          // Suggested Categories section
          if (searchQuery.trim().isEmpty &&
              searchResults.isEmpty &&
              suggestedCategories.isNotEmpty)
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Suggested Categories",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: suggestedCategories.map((category) {
                      return ActionChip(
                        label: Text(category),
                        onPressed: () {
                          _controller.text = category;
                          _onSearchConfirmed(context, ref, category);
                        },
                        backgroundColor: cs.primary.withOpacity(0.1),
                        labelStyle: TextStyle(
                          color: cs.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: StadiumBorder(
                          side: BorderSide(color: cs.primary, width: 1),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

          // Search Results / Empty state
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Padding(
                key: ValueKey(searchResults.length + searchQuery.hashCode),
                padding: const EdgeInsets.all(16.0),
                child: searchQuery.trim().isEmpty &&
                    suggestedCategories.isEmpty
                    ? const Center(
                  child: Text(
                    "Enter a search query to see results",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
                    : searchResults.isEmpty
                    ? const Center(
                  child: Text(
                    "No results found",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
                    : ListView.builder(
                  itemCount: searchResults.length,
                  itemBuilder: (context, index) {
                    final job = searchResults[index];
                    return JobCard(
                      jobId: job.id,
                      jobTitle: job.title,
                      companyName: job.companyName,
                      location: job.location,
                      salary: job.salary,
                      highlights: job.highlights,
                      jobDescription: job.jobDescription,
                      datePosted: job.datePosted,
                      expirationDate: job.expirationDate,
                      isSaved: false,
                      onSave: () =>
                          print("${job.title} saved!"), // TODO
                      benefits: job.benefits,
                      requirements: job.requirements,
                      onTap: () => context.push(
                        '/jobcenter/job/${job.id}',
                        extra: job,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
