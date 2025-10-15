class JobsCounts {
  final int? totalAvailableJobs;
  final int? filteredJobsCount;
  final int? currentPageCount;
  final int? remainingJobs;

  const JobsCounts({
    this.totalAvailableJobs,
    this.filteredJobsCount,
    this.currentPageCount,
    this.remainingJobs,
  });

  factory JobsCounts.fromJson(Map<String, dynamic> json) {
    return JobsCounts(
      totalAvailableJobs: json['total_available_jobs'] ?? 0,
      filteredJobsCount: json['filtered_jobs_count'] ?? 0,
      currentPageCount: json['current_page_count'] ?? 0,
      remainingJobs: json['remaining_jobs'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'total_available_jobs': totalAvailableJobs,
    'filtered_jobs_count': filteredJobsCount,
    'current_page_count': currentPageCount,
    'remaining_jobs': remainingJobs,
  };
}
