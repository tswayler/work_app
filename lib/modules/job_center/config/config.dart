class AppConfig {
  // Laravel backend base URLs
  static const String apiBaseUrl = "http://10.0.2.2:8000/api";
  static const String uploadsBaseUrl = "http://10.0.2.2:8000/storage";

  // API endpoints
  static String get uploadCvUrl => "$apiBaseUrl/cvs";      // POST to upload CV
  static String get getUserCvsUrl => "$apiBaseUrl/cvs";    // GET to fetch user's CVs
  static String get getJobsUrl => "$apiBaseUrl/jobs";      // GET jobs
  static String get loginUrl => "$apiBaseUrl/login";       // POST login

  // 🆕 Job Applications API
  static String get applyJobUrl => "$apiBaseUrl/applications";         // POST to apply
  static String get listApplicationsUrl => "$apiBaseUrl/applications"; // GET applications
  static String deleteApplicationUrl(String id) => "$apiBaseUrl/applications/$id"; // DELETE

  // Optional: remove if unused
  static String fileUrl(String relativePath) {
    if (relativePath.isEmpty) return '';

    // Case: Full URL (e.g. from Laravel like http://localhost:8000/storage/...)
    if (relativePath.startsWith('http')) {
      return relativePath.replaceFirst('http://localhost:8000', 'http://10.0.2.2:8000');
    }

    // Case: relative path
    final cleanPath = relativePath.startsWith('/') ? relativePath.substring(1) : relativePath;
    return "$uploadsBaseUrl/$cleanPath";
  }
}
