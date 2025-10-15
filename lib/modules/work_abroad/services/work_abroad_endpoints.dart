// lib/modules/work_abroad/services/work_abroad_endpoints.dart

/// Centralized endpoint definitions for the Work Abroad API.
/// This file exposes PUBLIC `/api/...` routes and legacy `/api/jobseeker/...`
/// endpoints used for authenticated flows.
///
/// Base Endpoint: https://workabroad.yea.gov.gh
class WorkAbroadEndpoints {
  // ============================================================
  // BASE URLs
  // ============================================================
  static const String _root = 'https://workabroad.yea.gov.gh';
  static const String _apiBase = '$_root/api';
  static const String _jobseekerBase = '$_apiBase/jobseeker';

  // Expose for debugging if needed
  static const String apiBase = _apiBase;
  static const String jobseekerBase = _jobseekerBase;

  // ============================================================
  // AUTHENTICATION (Jobseeker-scoped)
  // ============================================================
  static const String register = '$_jobseekerBase/register';
  static const String login = '$_jobseekerBase/login';
  static const String logout = '$_jobseekerBase/logout';

  // ============================================================
  // PROFILE (Jobseeker-scoped)
  // ============================================================
  static const String profile = '$_jobseekerBase/profile'; // GET
  static const String updateProfile = '$_jobseekerBase/profile'; // PUT/PATCH
  static const String uploadProfileImage = '$_jobseekerBase/profile/image'; // POST
  static const String deleteProfileImage = '$_jobseekerBase/profile/image'; // DELETE
  // Optional: alias if backend provides /me
  // static const String me = '$_jobseekerBase/me';

  // ============================================================
  // JOBS (PUBLIC — NEW)
  // ============================================================

  /// Base jobs endpoint: https://workabroad.yea.gov.gh/api/jobs
  static const String jobs = '$_apiBase/jobs';

  /// Get details for a specific job.
  static String jobDetail(int id) => '$_apiBase/jobs/$id';

  /// Jobs filtered by continent.
  static String jobsByContinent(int continentId) =>
      '$_apiBase/jobs/by-continent/$continentId';

  /// Jobs filtered by category.
  static String jobsByCategory(int categoryId) =>
      '$_apiBase/jobs/by-category/$categoryId';

  /// Jobs filtered by country.
  static String jobsByCountry(int countryId) =>
      '$_apiBase/jobs/by-country/$countryId';

  /// Build a custom URI for GET /api/jobs?search=...&per_page=...
  static Uri jobsUri({
    int? page,
    int? perPage,
    int? countryId,
    int? categoryId,
    int? continentId,
    String? gender,
    String? search,
  }) {
    final qp = <String, String>{};
    if (page != null) qp['page'] = '$page';
    if (perPage != null) qp['per_page'] = '$perPage';
    if (countryId != null) qp['country_id'] = '$countryId';
    if (categoryId != null) qp['category_id'] = '$categoryId';
    if (continentId != null) qp['continent_id'] = '$continentId';
    if (gender != null && gender.isNotEmpty) qp['gender'] = gender;
    if (search != null && search.isNotEmpty) qp['search'] = search;
    return Uri.parse(jobs).replace(queryParameters: qp.isEmpty ? null : qp);
  }

  // ============================================================
  // JOBS (LEGACY — Jobseeker-scoped)
  // ============================================================
  /// Legacy jobseeker endpoints (keep temporarily if backend still supports them)
  static const String workAbroadJobs = '$_jobseekerBase/work-abroad-jobs';
  static String workAbroadJobDetail(int id) =>
      '$_jobseekerBase/work-abroad-jobs/$id';
  static String legacyJobsByCategory(int categoryId) =>
      '$_jobseekerBase/work-abroad-jobs/category/$categoryId';
  static String legacyJobsByContinent(int continentId) =>
      '$_jobseekerBase/work-abroad-jobs/continent/$continentId';

  /// Legacy search (prefer jobsUri if using public API)
  static Uri searchJobsUri(String query) => Uri.parse('$_jobseekerBase/search-jobs')
      .replace(queryParameters: {'q': query});

  // ============================================================
  // APPLICATIONS (PUBLIC — NEW)
  // ============================================================
  /// POST /api/applications/apply
  /// Body: { "job_id": <int> }
  static const String applyToJob = '$_apiBase/applications/apply';

  /// GET /api/applications/my-applications
  /// Returns applications for the authenticated user.
  static const String myApplications = '$_apiBase/applications/my-applications';

  // (Optional helpers if you like working with Uri directly)
  static Uri applyToJobUri() => Uri.parse(applyToJob);
  static Uri myApplicationsUri() => Uri.parse(myApplications);

  // ============================================================
  // APPLICATIONS (LEGACY — Jobseeker-scoped)  ❗️Deprecated
  // ============================================================


  // ============================================================
  // CV (Jobseeker-scoped)
  // ============================================================
  static const String uploadCv = '$_jobseekerBase/cv/upload';
  static const String getCv = '$_jobseekerBase/cv';
  static const String deleteCv = '$_jobseekerBase/cv/delete';

  // ============================================================
  // TAXONOMY / LOOKUPS (PUBLIC)
  // ============================================================
  static const String jobCategories = '$_apiBase/job-categories'; // GET
  static const String jobContinents = '$_apiBase/continents'; // GET
  static const String countries = '$_apiBase/countries'; // GET (if exposed)

  // ============================================================
  // LOCATION DATA (PUBLIC)
  // ============================================================
  static const String regions = '$_apiBase/regions';

  static Uri districtsByRegionUri(int regionId) =>
      Uri.parse('$_apiBase/districts')
          .replace(queryParameters: {'region_id': '$regionId'});

  static const String allDistricts = '$_apiBase/districts';
}
