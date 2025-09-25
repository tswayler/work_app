import '../data/bmu_support_issues.dart';
import '../models/bmu_chat_message.dart';
import '../models/bmu_support_issue.dart';
import '../models/bmu_support_session.dart';

class SupportBotService {
  /// Start conversation
  static List<ChatMessage> startConversation(String issueId, String userName) {
    final issue = supportIssues.firstWhere(
          (i) => i.id == issueId,
      orElse: () => SupportIssue(id: "unknown", title: "Unknown", options: []),
    );

    return [
      ChatMessage(
        text: "Hello $userName 👋, you selected ${issue.title}.",
        isUser: false,
      ),
      if (issue.options.isNotEmpty)
        ChatMessage(text: "Please choose one of the options below 👇", isUser: false)
      else
        ChatMessage(
          text: "Sorry, I don’t have detailed steps for this issue yet.",
          isUser: false,
        ),
    ];
  }

  /// Handle replies step by step
  static List<ChatMessage> handleUserReply(
      SupportSession session,
      String reply,
      ) {
    final issue = supportIssues.firstWhere(
          (i) => i.id == session.issueId,
      orElse: () => SupportIssue(id: "unknown", title: "Unknown", options: []),
    );

    final lower = reply.toLowerCase();

    // Step 1: User selects a sub-issue
    final sub = issue.options.firstWhere(
          (o) => o.title.toLowerCase() == lower || o.id == lower,
      orElse: () => SupportSubIssue(id: "none", title: "", solutions: []),
    );

    if (sub.id != "none") {
      final msgs = <ChatMessage>[
        ChatMessage(text: "Okay, ${sub.title} it is 👍", isUser: false),
      ];

      if (sub.questions.isNotEmpty) {
        msgs.addAll(sub.questions.map((q) => ChatMessage(text: q, isUser: false)));
      } else {
        msgs.addAll(sub.solutions.map((s) => ChatMessage(text: s, isUser: false)));
        msgs.add(ChatMessage(
          text: "Did this solve your problem? Reply 👍 or 👎",
          isUser: false,
        ));
      }

      return msgs;
    }

    // Step 2: Satisfaction
    if (lower.contains("👍") || lower.contains("yes")) {
      return [ChatMessage(text: "Great 🎉 glad I could help! Closing session.", isUser: false)];
    }

    if (lower.contains("👎") || lower.contains("no")) {
      return [ChatMessage(text: "Sorry 😔 I’ll connect you to a support agent.", isUser: false)];
    }

    // Step 3: Fallback
    return [ChatMessage(text: "I didn’t understand that. Please pick an option or reply 👍/👎", isUser: false)];
  }
}
