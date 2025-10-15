// lib/modules/work_abroad/models/jobs/jobs_data.dart
import 'work_abroad_job_model.dart';
import 'jobs_counts.dart';
import 'jobs_pagination.dart';
import 'filters_applied.dart';

class JobsData {
  final List<WorkAbroadJobModel> jobs;
  final JobsCounts counts;
  final JobsPagination pagination;
  final FiltersApplied filters_applied;

  const JobsData({
    required this.jobs,
    required this.counts,
    required this.pagination,
    required this.filters_applied,
  });

  /// Safely coerce any dynamic into Map<String, dynamic>
  static Map<String, dynamic> _asMap(dynamic v) {
    if (v is Map<String, dynamic>) return v;
    if (v is Map) return Map<String, dynamic>.from(v as Map);
    return <String, dynamic>{};
  }

  /// Safely coerce any dynamic into List<Map<String, dynamic>>
  static List<Map<String, dynamic>> _asListOfMap(dynamic v) {
    if (v is List) {
      return v
          .where((e) => e is Map)
          .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }

  factory JobsData.fromJson(Map<String, dynamic> j) {
    // Common places where APIs put the jobs array:
    //  - jobs: [...]
    //  - data: [...]                     (bare list)
    //  - data: { data: [...] }           (Laravel paginator style)
    //  - items / records / results: [...]
    dynamic jobsRaw =
        j['jobs'] ?? j['data'] ?? j['items'] ?? j['records'] ?? j['results'];

    // If "data" is a map with a nested "data" list (paginators), use that inner list
    if (jobsRaw is Map || jobsRaw is Map<String, dynamic>) {
      final asMap = _asMap(jobsRaw);
      jobsRaw = asMap['data'] ?? asMap['jobs'] ?? asMap['items'];
    }

    // If still nothing, sometimes the WHOLE object is actually the list
    List<Map<String, dynamic>> jobList = _asListOfMap(jobsRaw);
    if (jobList.isEmpty && j is Map<String, dynamic> == false) {
      jobList = _asListOfMap(j);
    }

    // Parse supporting blocks, tolerating missing/odd shapes
    final countsMap = _asMap(j['counts']);
    final paginationMap = _asMap(j['pagination'] ?? j['meta'] ?? j['page']);
    final filtersMap = _asMap(
      j['filters_applied'] ?? j['applied_filters'] ?? j['filters'],
    );

    return JobsData(
      jobs: jobList.map(WorkAbroadJobModel.fromJson).toList(),
      counts: JobsCounts.fromJson(countsMap),
      pagination: JobsPagination.fromJson(paginationMap),
      filters_applied: FiltersApplied.fromJson(filtersMap),
    );
  }

  Map<String, dynamic> toJson() => {
    'jobs': jobs.map((e) => e.toJson()).toList(),
    'counts': counts.toJson(),
    'pagination': pagination.toJson(),
    'filters_applied': filters_applied.toJson(),
  };
}
