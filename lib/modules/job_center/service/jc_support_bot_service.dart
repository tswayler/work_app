// lib/modules/job_center/service/jc_support_bot_service.dart

import '../models/jc_chat_message.dart';
import '../models/jc_support_session.dart';
import '../data/jc_support_issues.dart';

class JCSupportBotService {
  /// Start a new conversation
  static List<JCChatMessage> startConversation(JCSupportSession session) {
    return [
      JCChatMessage(
        text: "👋 Hi ${session.userName.isNotEmpty ? session.userName : 'there'}! "
            "I’m your Job Center Assistant. Let’s get this sorted.",
        isUser: false,
      ),
      JCChatMessage(
        text: "Please choose one of the options below 👇",
        isUser: false,
      ),
    ];
  }

  /// Handle replies from user
  static List<JCChatMessage> handleUserReply(
      JCSupportSession session, String userInput) {
    final List<JCChatMessage> replies = [];

    final normalized = userInput.toLowerCase().trim();

    // ----- Sub-issue selection -----
    final issue = jcSupportIssues.firstWhere(
          (i) => i.id == session.issueId,
      orElse: () => JCSupportIssue(id: "unknown", title: "Unknown", options: []),
    );

    final subIssue = issue.options.firstWhere(
          (o) => o.id.toLowerCase() == normalized,
      orElse: () => JCSupportSubIssue(
        id: "unknown",
        title: "Unknown",
        solutions: ["Sorry, I didn’t understand that option."],
      ),
    );

    if (subIssue.id != "unknown") {
      replies.add(JCChatMessage(
        text: "Got it ✅ — *${subIssue.title}*.",
        isUser: false,
      ));

      for (final solution in subIssue.solutions) {
        replies.add(JCChatMessage(text: solution, isUser: false));
      }

      replies.add(JCChatMessage(
        text: "Did this solve your problem? 👍 / 👎",
        isUser: false,
      ));

      return replies;
    }

    // ----- Satisfaction feedback -----
    if (normalized == "👍" || normalized == "yes") {
      replies.add(JCChatMessage(
        text: "🎉 Glad I could help! Your session is now closed.",
        isUser: false,
      ));
    } else if (normalized == "👎" || normalized == "no") {
      replies.add(JCChatMessage(
        text: "😟 Sorry about that. I’ll escalate this issue to human support.",
        isUser: false,
      ));
    }

    return replies;
  }
}
