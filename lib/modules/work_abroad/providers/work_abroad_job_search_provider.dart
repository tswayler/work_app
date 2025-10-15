import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/jobs/work_abroad_job_model.dart';
import 'work_abroad_jobs_provider.dart';

/// Sort options for job listings
enum JobSortBy { createdAt, name, country }
enum SortDir { asc, desc }

/// 🔍 Search + filter object for jobs
class JobSearchFilter {
  /// Free-text across multiple fields (fanout)
  final String? q;

  /// Field-specific filters (partial match, case-insensitive)
  final String? title;         // → job.name
  final String? categoryName;  // → job.category?.name
  final String? continentName; // → job.continent?.name
  final String? countryName;   // → job.country?.name
  final String? description;   // → job.description

  /// Sorting
  final JobSortBy sortBy;
  final SortDir sortDir;

  const JobSearchFilter({
    this.q,
    this.title,
    this.categoryName,
    this.continentName,
    this.countryName,
    this.description,
    this.sortBy = JobSortBy.createdAt,
    this.sortDir = SortDir.desc,
  });

  JobSearchFilter copyWith({
    String? q,
    String? title,
    String? categoryName,
    String? continentName,
    String? countryName,
    String? description,
    JobSortBy? sortBy,
    SortDir? sortDir,
  }) {
    return JobSearchFilter(
      q: q ?? this.q,
      title: title ?? this.title,
      categoryName: categoryName ?? this.categoryName,
      continentName: continentName ?? this.continentName,
      countryName: countryName ?? this.countryName,
      description: description ?? this.description,
      sortBy: sortBy ?? this.sortBy,
      sortDir: sortDir ?? this.sortDir,
    );
  }

  /// Match a single job record
  bool matches(WorkAbroadJobModel j) {
    if (!_fanoutMatches(j, q)) return false;

    if (!_containsCI(j.name, title)) return false;
    if (!_containsCI(j.category?.name, categoryName)) return false;
    if (!_containsCI(j.continent?.name, continentName)) return false;
    if (!_containsCI(j.country?.name, countryName)) return false;
    if (!_containsCI(j.description, description)) return false;

    return true;
  }

  // ---------- helpers ----------
  bool _containsCI(String? source, String? query) {
    if (query == null || query.trim().isEmpty) return true;
    if (source == null || source.isEmpty) return false;
    return source.toLowerCase().contains(query.toLowerCase().trim());
  }

  bool _fanoutMatches(WorkAbroadJobModel j, String? query) {
    if (query == null || query.trim().isEmpty) return true;
    final q = query.toLowerCase().trim();

    bool hit(String? s) => (s ?? '').toLowerCase().contains(q);

    return hit(j.name) ||
        hit(j.category?.name) ||
        hit(j.continent?.name) ||
        hit(j.country?.name) ||
        hit(j.description);
  }
}

/// 🔹 Computed search over the latest loaded jobs
final jobSearchProvider =
Provider.family<List<WorkAbroadJobModel>, JobSearchFilter>((ref, filter) {
  final resAsync = ref.watch(workAbroadJobsProvider);

  return resAsync.maybeWhen(
    data: (res) {
      final all = res.data.jobs;
      if (all.isEmpty) return const <WorkAbroadJobModel>[];

      // Filter
      final results = all.where(filter.matches).toList(growable: false);

      // Sorting helpers
      int cmpAsc<T extends Comparable>(T a, T b) => a.compareTo(b);
      int cmpDesc<T extends Comparable>(T a, T b) => b.compareTo(a);

      DateTime _parseCreated(WorkAbroadJobModel j) {
        DateTime? tryParse(String? s) =>
            (s == null || s.isEmpty) ? null : DateTime.tryParse(s);
        return tryParse(j.createdAt) ??
            tryParse(j.startDate) ??
            tryParse(j.approvedAt) ??
            DateTime.fromMillisecondsSinceEpoch(0);
      }

      // Sort results
      results.sort((a, b) {
        switch (filter.sortBy) {
          case JobSortBy.createdAt:
            final ad = _parseCreated(a), bd = _parseCreated(b);
            return (filter.sortDir == SortDir.asc)
                ? cmpAsc(ad, bd)
                : cmpDesc(ad, bd);
          case JobSortBy.name:
            final an = (a.name ?? '').toLowerCase();
            final bn = (b.name ?? '').toLowerCase();
            return (filter.sortDir == SortDir.asc)
                ? cmpAsc(an, bn)
                : cmpDesc(an, bn);
          case JobSortBy.country:
            final ac = (a.country?.name ?? '').toLowerCase();
            final bc = (b.country?.name ?? '').toLowerCase();
            return (filter.sortDir == SortDir.asc)
                ? cmpAsc(ac, bc)
                : cmpDesc(ac, bc);
        }
      });

      return results;
    },
    orElse: () => const <WorkAbroadJobModel>[],
  );
});

/// 🔹 Convenience text-only search across all fields
final jobTextSearchProvider =
Provider.family<List<WorkAbroadJobModel>, String>((ref, q) {
  final filter = JobSearchFilter(q: q);
  return ref.watch(jobSearchProvider(filter));
});
