// lib/modules/work_abroad/presentation/screens/work_abroad_search_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:drop_down_search_field/drop_down_search_field.dart';

import '../../models/jobs/work_abroad_job_model.dart';
import '../../providers/work_abroad_jobs_provider.dart'; // returns WorkAbroadJobsApiResponse
import '../../providers/recent_searches_provider.dart';
import '../../theme/work_abroad_theme.dart';
import '../widgets/filter_bottom_sheet.dart';

class WorkAbroadSearchScreen extends ConsumerStatefulWidget {
  const WorkAbroadSearchScreen({super.key});

  @override
  ConsumerState<WorkAbroadSearchScreen> createState() =>
      _WorkAbroadSearchScreenState();
}

class _WorkAbroadSearchScreenState
    extends ConsumerState<WorkAbroadSearchScreen> {
  String _query = '';

  void _onJobSelected(WorkAbroadJobModel job) {
    setState(() => _query = job.name);
    ref.read(recentSearchesProvider.notifier).addQuery(job.name);
    ref.read(recentSearchesProvider.notifier).addJobId(job.id);

    context.pushNamed(
      'work-abroad-job-details',
      pathParameters: {'jobId': job.id.toString()},
    );
  }

  @override
  Widget build(BuildContext context) {
    final jobsAsync = ref.watch(workAbroadJobsProvider); // AsyncValue<WorkAbroadJobsApiResponse>
    final recent = ref.watch(recentSearchesProvider);

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final extras = theme.extension<WorkAbroadExtraColors>()!;

    // Helper to access the current jobs list safely
    List<WorkAbroadJobModel> _currentJobs() =>
        jobsAsync.maybeWhen(
          data: (res) => res.data.jobs,
          orElse: () => const <WorkAbroadJobModel>[],
        );

    // Resolve “Recently viewed” by IDs present in the current jobs page
    final jobsList = _currentJobs();
    final recentlyViewed = recent.jobIds
        .map((id) => jobsList.firstWhere(
          (j) => j.id == id,
      orElse: () => null as WorkAbroadJobModel,
    ))
        .whereType<WorkAbroadJobModel>()
        .toList();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: extras.darkHeaderBlue,
          elevation: 0,
          flexibleSpace: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cs.onPrimary.withOpacity(0.1),
                  ),
                  child: IconButton(
                    icon: Icon(LucideIcons.arrowLeft, color: cs.onPrimary),
                    onPressed: () => context.pop(),
                  ),
                ),
                const SizedBox(height: 8),

                // Search + Filter Row
                Row(
                  children: [
                    // Search field (themed)
                    Expanded(
                      child: DropDownSearchField<WorkAbroadJobModel>(
                        displayAllSuggestionWhenTap: false,
                        isMultiSelectDropdown: false,
                        textFieldConfiguration: TextFieldConfiguration(
                          style: theme.textTheme.bodyMedium,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: cs.surfaceVariant.withOpacity(0.5),
                            hintText: "Search for a job...",
                            hintStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                            prefixIcon: Icon(Icons.search,
                                color: cs.onSurfaceVariant),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        suggestionsCallback: (pattern) async {
                          if (pattern.isEmpty) return [];
                          final lower = pattern.toLowerCase();
                          final jobs = _currentJobs();
                          return jobs.where((job) {
                            final country = job.country?.name ?? '';
                            final continent = job.continent?.name ?? '';
                            return job.name.toLowerCase().contains(lower) ||
                                country.toLowerCase().contains(lower) ||
                                continent.toLowerCase().contains(lower) ||
                                (job.description ?? '')
                                    .toLowerCase()
                                    .contains(lower);
                          }).toList();
                        },
                        itemBuilder: (context, WorkAbroadJobModel job) {
                          final country = job.country?.name ?? '';
                          final continent = job.continent?.name ?? '';
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 4, horizontal: 8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: cs.surface,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: cs.shadow.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  radius: 20,
                                  backgroundColor: cs.primary.withOpacity(0.15),
                                  child: Text(
                                    job.name.isNotEmpty
                                        ? job.name[0].toUpperCase()
                                        : '?',
                                    style:
                                    theme.textTheme.titleMedium?.copyWith(
                                      color: cs.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  job.name,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface,
                                  ),
                                ),
                                subtitle: Text(
                                  [country, continent]
                                      .where((e) => e.isNotEmpty)
                                      .join(' • '),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        onSuggestionSelected: (job) => _onJobSelected(job),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Filter button
                    Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        color: cs.surfaceVariant.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(LucideIcons.slidersHorizontal,
                            color: cs.onSurface),
                        onPressed: () {
                          final jobs = _currentJobs();
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(16)),
                            ),
                            builder: (context) => WorkAbroadFilterSheet(
                              categories: jobs
                                  .map((j) => j.category?.name ?? '')
                                  .where((s) => s.isNotEmpty)
                                  .toSet()
                                  .toList(),
                              countries: jobs
                                  .map((j) => j.country?.name ?? '')
                                  .where((s) => s.isNotEmpty)
                                  .toSet()
                                  .toList(),
                              continents: jobs
                                  .map((j) => j.continent?.name ?? '')
                                  .where((s) => s.isNotEmpty)
                                  .toSet()
                                  .toList(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Divider(height: 1, thickness: 1, color: cs.outlineVariant),
          jobsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: LinearProgressIndicator(),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Failed to load jobs: $e',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: cs.error)),
            ),
            data: (_) {
              final jobs = _currentJobs(); // already extracted
              if (recent.queries.isEmpty && recentlyViewed.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (recent.queries.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Searches',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref
                                .read(recentSearchesProvider.notifier)
                                .clearQueries(),
                            child: Text(
                              "Clear All",
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: cs.primary),
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: recent.queries
                            .map((q) => _SearchChip(
                          label: q,
                          onTap: (val) {
                            final job = jobs.firstWhere(
                                  (j) => j.name == val,
                              orElse: () => null as WorkAbroadJobModel,
                            );
                            if (job != null) _onJobSelected(job);
                          },
                        ))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (recentlyViewed.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Recently Viewed",
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              // optional: navigate to a Saved/Recent screen
                            },
                            child: Text(
                              "See All",
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: cs.primary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 140,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: recentlyViewed.length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final job = recentlyViewed[index];
                            final country = job.country?.name ?? '';
                            final continent = job.continent?.name ?? '';
                            return GestureDetector(
                              onTap: () => _onJobSelected(job),
                              child: Container(
                                width: 220,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: cs.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: cs.shadow.withOpacity(0.05),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                  border: Border.all(color: cs.outlineVariant),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      job.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      // No companyName in 1:1 model; show category or blank
                                      job.category?.name ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    const Spacer(),
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          [country, continent]
                                              .where((e) => e.isNotEmpty)
                                              .join(' • '),
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                        Icon(Icons.chevron_right,
                                            size: 18,
                                            color: cs.onSurfaceVariant),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          Divider(height: 1, thickness: 1, color: cs.outlineVariant),
        ],
      ),
    );
  }
}

class _SearchChip extends StatelessWidget {
  final String label;
  final void Function(String) onTap;

  const _SearchChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ActionChip(
      label: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: cs.onSurface),
      ),
      onPressed: () => onTap(label),
      backgroundColor: cs.surfaceVariant.withOpacity(0.3),
      shape: StadiumBorder(
        side: BorderSide(color: cs.outlineVariant, width: 1.0),
      ),
    );
  }
}
