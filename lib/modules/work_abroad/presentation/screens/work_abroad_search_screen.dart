// lib/modules/work_abroad/presentation/screens/work_abroad_search_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart'; // ✅ for pushNamed

import '../../models/work_abroad_job_model.dart';
import '../../providers/work_abroad_job_search_provider.dart';
import '../../providers/work_abroad_jobs_provider.dart';          // for all jobs
import '../../providers/recent_searches_provider.dart';          // recent queries + viewed

class WorkAbroadSearchScreen extends ConsumerStatefulWidget {
  const WorkAbroadSearchScreen({super.key});

  @override
  ConsumerState<WorkAbroadSearchScreen> createState() => _WorkAbroadSearchScreenState();
}

class _WorkAbroadSearchScreenState extends ConsumerState<WorkAbroadSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchSubmitted(String query) {
    final q = query.trim();
    FocusScope.of(context).unfocus(); // close keyboard on submit
    setState(() => _query = q);
    if (q.isNotEmpty) {
      ref.read(recentSearchesProvider.notifier).addQuery(q); // save to recent
    }
  }

  void _onChipTapped(String label) {
    _searchController.text = label;
    _onSearchSubmitted(label);
  }

  JobSearchFilter _currentFilter() {
    final q = _query.trim();
    if (q.isEmpty) return const JobSearchFilter();
    return JobSearchFilter(q: q); // ✅ free-text across allowed fields
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _query.trim().isNotEmpty;

    // Only watch the provider when there IS a query.
    final List<WorkAbroadJobModel> jobs = hasQuery
        ? ref.watch(jobSearchProvider(_currentFilter()))
        : const <WorkAbroadJobModel>[];

    final recent = ref.watch(recentSearchesProvider);
    final allJobs = ref.watch(workAbroadJobsProvider);

    // Resolve recently viewed jobs from stored IDs (skip if removed)
    final recentlyViewed = recent.jobIds
        .map((id) => allJobs.where((j) => j.id == id).toList())
        .where((list) => list.isNotEmpty)
        .map((list) => list.first)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Search Jobs',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSearchField(hasQuery),
            const SizedBox(height: 24),
            _buildRecentSection(recent, recentlyViewed),
            const SizedBox(height: 16),

            // Results only if user searched
            Expanded(
              child: hasQuery
                  ? _buildResults(jobs)
                  : Center(
                child: Text(
                  'Start typing and press search.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField(bool hasQuery) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              onSubmitted: _onSearchSubmitted,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search by title, company, summary…',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (hasQuery)
            IconButton(
              tooltip: 'Clear',
              icon: const Icon(Icons.close, size: 20, color: Colors.black54),
              onPressed: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            )
          else
            IconButton(
              icon: const Icon(LucideIcons.slidersHorizontal, size: 20, color: Colors.black54),
              onPressed: () {
                // TODO: open filters bottom sheet (continent/category/age/salary/country/region)
              },
            ),
        ],
      ),
    );
  }

  /// Recent Searches + Recently Viewed
  Widget _buildRecentSection(RecentSearchesState recent, List<WorkAbroadJobModel> recentlyViewed) {
    final hasAnything = recent.queries.isNotEmpty || recentlyViewed.isNotEmpty;
    if (!hasAnything) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Recent Searches ---
        if (recent.queries.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recent Searches', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              TextButton(
                onPressed: () => ref.read(recentSearchesProvider.notifier).clearQueries(),
                child: const Text('Clear', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: recent.queries
                .map((q) => _SearchChip(label: q, onTap: _onChipTapped))
                .toList(),
          ),
          const SizedBox(height: 16),
        ],

        // --- Recently Viewed Jobs ---
        if (recentlyViewed.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recently Viewed', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              TextButton(
                onPressed: () => ref.read(recentSearchesProvider.notifier).clearJobs(),
                child: const Text('Clear', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ListView.separated(
            itemCount: recentlyViewed.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final j = recentlyViewed[index];
              return ListTile(
                dense: true,
                leading: const Icon(Icons.history),
                title: Text(j.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  '${j.companyName} • ${j.continentName ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  // ✅ Navigate to details via named route + path param
                  context.pushNamed(
                    'work-abroad-job-details',
                    pathParameters: {'jobId': j.id.toString()},
                  );
                },
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildResults(List<WorkAbroadJobModel> jobs) {
    if (jobs.isEmpty) {
      return const Center(child: Text('No jobs found for your search.'));
    }
    return ListView.builder(
      itemCount: jobs.length,
      itemBuilder: (context, index) {
        final job = jobs[index];
        return ListTile(
          leading: const Icon(Icons.work_outline),
          title: Text(job.title),
          subtitle: Text('${job.companyName} • ${job.continentName ?? ''}'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            // Track recently viewed
            ref.read(recentSearchesProvider.notifier).addJobId(job.id);

            // ✅ Navigate to details via named route + path param
            context.pushNamed(
              'work-abroad-job-details',
              pathParameters: {'jobId': job.id.toString()},
            );
          },
        );
      },
    );
  }
}

class _SearchChip extends StatelessWidget {
  final String label;
  final void Function(String) onTap;

  const _SearchChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: () => onTap(label),
      backgroundColor: Colors.white,
      side: BorderSide(color: Colors.grey.shade300),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    );
  }
}
