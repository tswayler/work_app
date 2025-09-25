// lib/modules/job_center/data/jc_support_issues.dart

class JCSupportSubIssue {
  final String id;
  final String title;
  final List<String> solutions;

  const JCSupportSubIssue({
    required this.id,
    required this.title,
    required this.solutions,
  });
}

class JCSupportIssue {
  final String id;
  final String title;
  final List<JCSupportSubIssue> options;

  const JCSupportIssue({
    required this.id,
    required this.title,
    required this.options,
  });
}

/// Example Job Center Support Issues
final List<JCSupportIssue> jcSupportIssues = [
  JCSupportIssue(
    id: "job_application",
    title: "Job Application Issues",
    options: [
      JCSupportSubIssue(
        id: "cannot_apply",
        title: "Unable to apply for a job",
        solutions: [
          "✅ Ensure you have uploaded a CV in your profile.",
          "✅ Check if the job is still active/open.",
          "✅ Try logging out and back in, then reattempt.",
        ],
      ),
      JCSupportSubIssue(
        id: "cv_upload",
        title: "Problems uploading CV",
        solutions: [
          "📄 Ensure your CV is in PDF format under 2MB.",
          "📶 Check your internet connection before uploading.",
          "⚙️ If issue persists, try from another device or browser.",
        ],
      ),
    ],
  ),

  JCSupportIssue(
    id: "search",
    title: "Search Issues",
    options: [
      JCSupportSubIssue(
        id: "no_results",
        title: "No jobs showing in search",
        solutions: [
          "🔍 Try broadening your search filters.",
          "🌍 Ensure location is set correctly.",
          "🔄 Refresh the search page or app.",
        ],
      ),
      JCSupportSubIssue(
        id: "filters",
        title: "Filters not working",
        solutions: [
          "⚙️ Clear all filters and reapply.",
          "📱 Update the app to the latest version.",
          "🔄 Restart the app and try again.",
        ],
      ),
    ],
  ),

  JCSupportIssue(
    id: "account",
    title: "Account & Profile",
    options: [
      JCSupportSubIssue(
        id: "profile_incomplete",
        title: "Profile incomplete",
        solutions: [
          "👤 Ensure all required fields (name, phone, education) are filled.",
          "📄 Upload a CV and a profile picture if required.",
        ],
      ),
      JCSupportSubIssue(
        id: "cannot_edit",
        title: "Cannot edit profile",
        solutions: [
          "🔒 Make sure you’re logged in.",
          "📱 Try from another device if the issue persists.",
        ],
      ),
    ],
  ),
];
