// lib/services/bot_responses.dart
import '../models/bmu_chat_message.dart';

/// Defines canned responses for specific issue/option combinations
class BotResponses {
  static final Map<String, Map<String, List<String>>> responses = {
    'Login Issues': {
      'Forgot Password': [
        "To reset your password, go to the login screen and tap 'Forgot Password'.",
        "Follow the instructions sent to your registered phone or email 📲.",
        "Did this solve your problem?",
      ],
      'Wrong YEA ID / Phone': [
        "Please make sure your YEA ID or phone number is correct and registered with us.",
        "If you recently changed your number, kindly update it at your district office.",
        "Still having issues?",
      ],
      'OTP not received': [
        "Check if your phone has good network coverage 📶.",
        "Sometimes SMS delays occur — wait 2-3 minutes.",
        "If you still don’t get it, try again or choose 'Other'.",
      ],
    },
    'Payment Issues': {
      'Missing payment': [
        "Please confirm your payment cycle and check your payment history.",
        "If it’s missing, contact your district coordinator.",
      ],
      'Wrong amount': [
        "Ensure your timesheet was correctly submitted and approved.",
        "If the issue persists, contact the payroll team.",
      ],
      'Delay in disbursement': [
        "Sometimes payments may take 24-48hrs to reflect depending on your network.",
      ],
    },
    'Account Locked': {
      'Too many failed login attempts': [
        "Your account may be temporarily locked for security reasons.",
        "Wait 30 minutes and try again, or reset your password.",
      ],
      'Security reasons': [
        "If your account was locked for suspicious activity, kindly visit the YEA office for verification.",
      ],
    },
    'App Crashes': {
      'Crashes on startup': [
        "Make sure your app is updated to the latest version from the Play Store.",
        "Clear the app cache and try again.",
      ],
      'Crashes during timesheet submission': [
        "Check your internet connection before submitting.",
        "If it still crashes, report this via 'Other' so our devs can look into it.",
      ],
    },
  };

  /// Returns a list of bot messages for the chosen option
  static List<ChatMessage> getResponses(String category, String option) {
    final msgs = responses[category]?[option];
    if (msgs == null) {
      return [
        ChatMessage(
          text: "Please describe your issue in detail 👇",
          isUser: false,
        ),
      ];
    }
    return msgs.map((t) => ChatMessage(text: t, isUser: false)).toList();
  }
}
