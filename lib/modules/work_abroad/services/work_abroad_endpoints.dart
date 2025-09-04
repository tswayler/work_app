class WorkAbroadEndpoints {
  //static const String baseUrl = "http://10.0.2.2:8000/api";

  //static const String baseUrl = "http://192.168.1.97:8000/api";
  static const String baseUrl = "https://workabroad.yea.gov.gh/api/jobseeker";

  // ✅ Auth endpoints
  static const String register = "$baseUrl/register";
  static const String login = "$baseUrl/login";
  static const String logout = "$baseUrl/logout";

  // ✅ Profile Endpoints
  static const String profile = "$baseUrl/profile";
  static const String updateProfile = "$baseUrl/profile"; // PUT
  static const String uploadProfileImage = "$baseUrl/profile/image"; // POST
  static const String deleteProfileImage = "$baseUrl/profile/image"; // DELETE

  // ✅ Job Categories endpoint (PUBLIC)
  static const String jobCategories = "$baseUrl/job-categories";

  // ✅ Job Continents endpoint (PUBLIC)
  static const String jobContinents = "$baseUrl/continents";

  // ✅ Work Abroad Jobs (PUBLIC)
  static const String workAbroadJobs = "$baseUrl/work-abroad-jobs";
  static String workAbroadJobDetail(int id) => "$baseUrl/work-abroad-jobs/$id";

  // ✅ Filtered Jobs
  static String jobsByCategory(int categoryId) =>
      "$baseUrl/work-abroad-jobs/category/$categoryId";
  static String jobsByContinent(int continentId) =>
      "$baseUrl/work-abroad-jobs/continent/$continentId";

  // ✅ Job Search (NEW)
  static String searchJobs(String query) =>
      "$baseUrl/search-jobs?q=$query";

  // ✅ Applied Jobs
  static const String appliedJobs = "$baseUrl/applied-jobs";
  static const String applyJob = "$baseUrl/apply-job";
  static String cancelApplication(int id) =>
      "$baseUrl/applied-jobs/$id";

  // ✅ CV Endpoints
  static const String uploadCv = "$baseUrl/cv/upload";   // POST
  static const String getCv = "$baseUrl/cv";             // GET
  static const String deleteCv = "$baseUrl/cv/delete";   // DELETE
}
