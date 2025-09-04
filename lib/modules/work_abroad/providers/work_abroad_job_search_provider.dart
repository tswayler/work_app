import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/work_abroad_job_model.dart';
import 'work_abroad_jobs_provider.dart'; // <- your list source

/// Optional sort options (doesn't affect what fields are searchable)
enum JobSortBy { postedDate, title, companyName, country }
enum SortDir { asc, desc }

/// Search by *all* non-id, non-date fields of WorkAbroadJobModel.
/// - You can pass specific fields (title/company/categoryName/...),
///   or just pass `q:` to search across *all* allowed fields.
class JobSearchFilter {
  // Free-text fan-out across all allowed fields
  final String? q;

  // Field-specific filters (case-insensitive, partial)
  final String? title;
  final String? companyName;
  final String? categoryName;
  final String? continentName;
  final String? region;
  final String? country;
  final String? salary;   // string contains
  final String? ageRange; // string contains
  final String? summary;

  // Sorting (optional; dates aren't used for matching, only ordering)
  final JobSortBy sortBy;
  final SortDir sortDir;

  const JobSearchFilter({
    this.q,
    this.title,
    this.companyName,
    this.categoryName,
    this.continentName,
    this.region,
    this.country,
    this.salary,
    this.ageRange,
    this.summary,
    this.sortBy = JobSortBy.postedDate,
    this.sortDir = SortDir.desc,
  });

  JobSearchFilter copyWith({
    String? q,
    String? title,
    String? companyName,
    String? categoryName,
    String? continentName,
    String? region,
    String? country,
    String? salary,
    String? ageRange,
    String? summary,
    JobSortBy? sortBy,
    SortDir? sortDir,
  }) {
    return JobSearchFilter(
      q: q ?? this.q,
      title: title ?? this.title,
      companyName: companyName ?? this.companyName,
      categoryName: categoryName ?? this.categoryName,
      continentName: continentName ?? this.continentName,
      region: region ?? this.region,
      country: country ?? this.country,
      salary: salary ?? this.salary,
      ageRange: ageRange ?? this.ageRange,
      summary: summary ?? this.summary,
      sortBy: sortBy ?? this.sortBy,
      sortDir: sortDir ?? this.sortDir,
    );
  }

  bool matches(WorkAbroadJobModel j) {
    // ---- Free text across allowed fields (no ids/dates) ----
    if (!_fanoutMatches(j, q)) return false;

    // ---- Field-specific contains (case-insensitive) ----
    if (!_containsCI(j.title, title)) return false;
    if (!_containsCI(j.companyName, companyName)) return false;
    if (!_containsCI(j.categoryName, categoryName)) return false;
    if (!_containsCI(j.continentName, continentName)) return false;
    if (!_containsCI(j.region, region)) return false;
    if (!_containsCI(j.country, country)) return false;
    if (!_containsCI(j.salary, salary)) return false;       // string match
    if (!_containsCI(j.ageRange, ageRange)) return false;   // string match
    if (!_containsCI(j.summary, summary)) return false;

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

    return hit(j.title) ||
        hit(j.companyName) ||
        hit(j.categoryName) ||
        hit(j.continentName) ||
        hit(j.region) ||
        hit(j.country) ||
        hit(j.salary) ||
        hit(j.ageRange) ||
        hit(j.summary);
    // Note: ids & dates intentionally excluded here
  }
}

/// Pure computed search over your existing jobs list.
final jobSearchProvider =
Provider.family<List<WorkAbroadJobModel>, JobSearchFilter>((ref, filter) {
  final all = ref.watch(workAbroadJobsProvider); // from your controller
  if (all.isEmpty) return const [];

  final results = all.where(filter.matches).toList(growable: false);

  // ---- Sorting (does not affect "searchable fields") ----
  int cmpAsc<T extends Comparable>(T a, T b) => a.compareTo(b);
  int cmpDesc<T extends Comparable>(T a, T b) => b.compareTo(a);

  results.sort((a, b) {
    switch (filter.sortBy) {
      case JobSortBy.postedDate:
        return (filter.sortDir == SortDir.asc)
            ? cmpAsc(a.postedDate, b.postedDate)
            : cmpDesc(a.postedDate, b.postedDate);
      case JobSortBy.title:
        return (filter.sortDir == SortDir.asc)
            ? cmpAsc(a.title.toLowerCase(), b.title.toLowerCase())
            : cmpDesc(a.title.toLowerCase(), b.title.toLowerCase());
      case JobSortBy.companyName:
        return (filter.sortDir == SortDir.asc)
            ? cmpAsc(a.companyName.toLowerCase(), b.companyName.toLowerCase())
            : cmpDesc(a.companyName.toLowerCase(), b.companyName.toLowerCase());
      case JobSortBy.country:
        return (filter.sortDir == SortDir.asc)
            ? cmpAsc(a.country.toLowerCase(), b.country.toLowerCase())
            : cmpDesc(a.country.toLowerCase(), b.country.toLowerCase());
    }
  });

  return results;
});

/// Convenience for text-only search: fans out across all allowed fields.
final jobTextSearchProvider =
Provider.family<List<WorkAbroadJobModel>, String>((ref, q) {
  final filter = JobSearchFilter(q: q);
  return ref.watch(jobSearchProvider(filter));
});
