import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/jobs/jobs_repository.dart';
import '../models/jobs/jobs_api_response.dart';

/// ------------------------------------------------------------
/// FILTER MODEL
/// ------------------------------------------------------------
class JobsFilter {
  final int? countryId;
  final int? categoryId;
  final int? continentId;
  final String? gender;
  final String? search;

  const JobsFilter({
    this.countryId,
    this.categoryId,
    this.continentId,
    this.gender,
    this.search,
  });

  JobsFilter copyWith({
    int? countryId,
    int? categoryId,
    int? continentId,
    String? gender,
    String? search,
  }) {
    return JobsFilter(
      countryId: countryId ?? this.countryId,
      categoryId: categoryId ?? this.categoryId,
      continentId: continentId ?? this.continentId,
      gender: gender ?? this.gender,
      search: search ?? this.search,
    );
  }

  bool get hasAnyFilter =>
      countryId != null ||
          categoryId != null ||
          continentId != null ||
          (gender != null && gender!.isNotEmpty) ||
          (search != null && search!.isNotEmpty);

  @override
  String toString() => '''
JobsFilter(
  countryId: $countryId, 
  categoryId: $categoryId, 
  continentId: $continentId, 
  gender: $gender, 
  search: $search
)''';
}

/// ------------------------------------------------------------
/// REPOSITORY PROVIDER
/// ------------------------------------------------------------
final _repoProvider = Provider<JobsRepository>((ref) => const JobsRepository());

/// ------------------------------------------------------------
/// FILTER & PAGINATION STATE PROVIDERS
/// ------------------------------------------------------------
final jobsFilterProvider = StateProvider<JobsFilter>((ref) => const JobsFilter());
final jobsPageProvider = StateProvider<int>((ref) => 1);
final jobsPerPageProvider = Provider<int>((ref) => 10);

/// ------------------------------------------------------------
/// MAIN JOBS PROVIDER
///   Fetches from /api/jobs with filters & pagination
/// ------------------------------------------------------------
final workAbroadJobsProvider =
FutureProvider.autoDispose<WorkAbroadJobsApiResponse>((ref) async {
  final repo = ref.watch(_repoProvider);
  final filter = ref.watch(jobsFilterProvider);
  final page = ref.watch(jobsPageProvider);
  final perPage = ref.watch(jobsPerPageProvider);

  // Automatically refresh when filter or page changes
  ref.keepAlive();

  return repo.fetchJobs(
    page: page,
    perPage: perPage,
    countryId: filter.countryId,
    categoryId: filter.categoryId,
    continentId: filter.continentId,
    gender: filter.gender,
    search: filter.search,
  );
});

/// ------------------------------------------------------------
/// BY-CATEGORY / BY-CONTINENT / BY-COUNTRY PROVIDERS
///   These call dedicated endpoints like /api/jobs/by-category/{id}
/// ------------------------------------------------------------
final jobsByCategoryProvider =
FutureProvider.family.autoDispose<WorkAbroadJobsApiResponse, int>(
      (ref, categoryId) async {
    final repo = ref.watch(_repoProvider);
    return repo.fetchJobsByCategory(categoryId);
  },
);

final jobsByContinentProvider =
FutureProvider.family.autoDispose<WorkAbroadJobsApiResponse, int>(
      (ref, continentId) async {
    final repo = ref.watch(_repoProvider);
    return repo.fetchJobsByContinent(continentId);
  },
);

final jobsByCountryProvider =
FutureProvider.family.autoDispose<WorkAbroadJobsApiResponse, int>(
      (ref, countryId) async {
    final repo = ref.watch(_repoProvider);
    return repo.fetchJobsByCountry(countryId);
  },
);

/// ------------------------------------------------------------
/// JOB DETAILS PROVIDER
/// ------------------------------------------------------------
final jobDetailProvider =
FutureProvider.family.autoDispose<WorkAbroadJobsApiResponse, int>(
      (ref, jobId) async {
    final repo = ref.watch(_repoProvider);
    return repo.fetchJobDetail(jobId);
  },
);

/// ✅ Job count provider
final jobCountProvider = Provider<int>((ref) {
  final asyncJobs = ref.watch(workAbroadJobsProvider);
  return asyncJobs.maybeWhen(
    data: (resp) => resp.data.jobs.length,
    orElse: () => 0,
  );
});
