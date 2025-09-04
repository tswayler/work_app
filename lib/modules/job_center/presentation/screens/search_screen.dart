import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../models/job_model.dart';
import '../../providers/job_provider.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/job_card.dart';



// Search query
final searchQueryProvider = StateProvider<String>((ref) => '');

// Search results
final searchResultsProvider = StateProvider<List<Job>>((ref) => []);

// Recently searched (up to 8 terms)
final recentlySearchedProvider = StateNotifierProvider<RecentlySearchedNotifier, List<String>>((ref) {
  return RecentlySearchedNotifier();
});

class RecentlySearchedNotifier extends StateNotifier<List<String>> {
  RecentlySearchedNotifier() : super([]);

  void addSearchTerm(String term) {
    if (term.trim().isEmpty) return;
    final updated = [...state];
    updated.remove(term); // Remove if it already exists
    updated.insert(0, term); // Insert at the top
    if (updated.length > 8) updated.removeLast(); // Keep max 8
    state = updated;
  }
}

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  void _updateSearchResults(WidgetRef ref, String query) {
    final jobState = ref.read(jobProvider); // ✅ Get JobState
    final allResults = jobState.jobs.values.expand((jobList) => jobList).toList(); // ✅ Works now

    final results = allResults
        .where((job) {
      final queryLower = query.toLowerCase();
      return job.title.toLowerCase().contains(queryLower) ||
          job.companyName.toLowerCase().contains(queryLower) ||
          job.location.toLowerCase().contains(queryLower) ||
          job.salary.toLowerCase().contains(queryLower); // ⚠️ Optional: Convert salary to string?
    }).toList();

    ref.read(searchResultsProvider.notifier).state = results;
  }


  void _onSearchConfirmed(BuildContext context, WidgetRef ref, String query) {
    ref.read(searchQueryProvider.notifier).state = query;
    _updateSearchResults(ref, query);
    ref.read(recentlySearchedProvider.notifier).addSearchTerm(query);
    FocusScope.of(context).unfocus();
  }

  void _onFilterApply(BuildContext context, WidgetRef ref, Map<String, dynamic> filters) {
    final jobState = ref.read(jobProvider); // ✅ Get JobState
    final allResults = jobState.jobs.values.expand((jobList) => jobList).toList(); // ✅ Access Map<String, List<Job>>

    final filteredResults = allResults.where((job) {
      if (filters['location'] != null && filters['location'].isNotEmpty) {
        return job.location.toLowerCase().contains(filters['location'].toLowerCase());
      }
      return true;
    }).toList();
    ref.read(searchResultsProvider.notifier).state = filteredResults;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(searchResultsProvider);
    final recentlySearched = ref.watch(recentlySearchedProvider);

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
                TextField(
                  onChanged: (query) {
                    ref.read(searchQueryProvider.notifier).state = query;
                    if (query.trim().isEmpty) {
                      ref.read(searchResultsProvider.notifier).state = [];
                    } else {
                      _updateSearchResults(ref, query);
                    }
                  },
                  onSubmitted: (query) => _onSearchConfirmed(context, ref, query),
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: IconButton(
                      icon: const Icon(LucideIcons.slidersHorizontal, color: Colors.white70),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                          ),
                          builder: (context) {
                            return FilterBottomSheet(
                              onApply: (filters) => _onFilterApply(context, ref, filters),
                              scrollController: ScrollController(),
                            );
                          },
                        );
                      },
                    ),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.3),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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
      body: Column(
        children: [
          Divider(height: 1, thickness: 1, color: Colors.grey.shade300),
          if (recentlySearched.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Recently Searched',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                      onPressed: () {
                        final term = recentlySearched[index];
                        _onSearchConfirmed(context, ref, term);
                      },
                      backgroundColor: Colors.grey[200],
                      shape: StadiumBorder(
                        side: BorderSide(color: Colors.grey[300]!, width: 1.0),
                      ),
                    ),
                  );
                },
              ),
            ),
          Divider(height: 1, thickness: 1, color: Colors.grey.shade300),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: searchQuery.trim().isEmpty
                  ? const Center(child: Text("Enter a search query to see results", style: TextStyle(color: Colors.grey)))
                  : searchResults.isEmpty
                  ? const Center(child: Text("No results found", style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final job = searchResults[index];
                  return JobCard(
                    jobId: job.id,
                    jobTitle: job.title,
                    companyName: job.companyName,
                    location: job.location,
                    salary: job.salary, // if job.salary is a double
                    highlights: job.highlights,
                    jobDescription: job.jobDescription,
                    datePosted: job.datePosted,
                    expirationDate: job.expirationDate,
                    isSaved: false,
                    onSave: () => print("${job.title} saved!"),
                    benefits: job.benefits,
                    requirements: job.requirements,
                    onTap: () {},
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension on double {
  toLowerCase() {}
}
