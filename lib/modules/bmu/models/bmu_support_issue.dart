class SupportSubIssue {
  final String id;                 // e.g. "forgot_password"
  final String title;              // e.g. "Forgot Password"
  final List<String> questions;    // clarifying questions
  final List<String> solutions;    // solutions for this sub-issue

  const SupportSubIssue({
    required this.id,
    required this.title,
    this.questions = const [],
    this.solutions = const [],
  });
}

class SupportIssue {
  final String id;                     // e.g. "login_issues"
  final String title;                  // e.g. "Login Issues"
  final List<SupportSubIssue> options; // sub-issues under this major issue

  const SupportIssue({
    required this.id,
    required this.title,
    this.options = const [],
  });
}
