import '../models/bmu_support_issue.dart';

const List<SupportIssue> supportIssues = [
  SupportIssue(
    id: "login_issues",
    title: "Login Issues",
    options: [
      SupportSubIssue(
        id: "forgot_password",
        title: "Forgot Password",
        questions: ["Did you already try resetting your password?"],
        solutions: [
          "Go to the login screen and tap 'Forgot Password'.",
          "Follow the reset instructions sent to your phone/email.",
        ],
      ),
      SupportSubIssue(
        id: "wrong_id_or_phone",
        title: "Wrong YEA ID / Phone",
        solutions: [
          "Please make sure your YEA ID or phone number is correct and registered with us.",
          "If you recently changed your number, kindly update it at your district office.",
        ],
      ),
      SupportSubIssue(
        id: "otp_not_received",
        title: "OTP not received",
        solutions: [
          "Check your network signal 📶.",
          "Sometimes SMS is delayed. Wait 2–3 minutes.",
          "If still no OTP, try again or contact support.",
        ],
      ),
    ],
  ),
  SupportIssue(
    id: "payment_issues",
    title: "Payment Issues",
    options: [
      SupportSubIssue(
        id: "missing_payment",
        title: "Missing Payment",
        solutions: [
          "Please confirm your payment cycle and check your history.",
          "If it’s missing, contact your district coordinator.",
        ],
      ),
      SupportSubIssue(
        id: "wrong_amount",
        title: "Wrong Amount",
        solutions: [
          "Ensure your timesheet was correctly submitted and approved.",
          "If the issue persists, contact the payroll team.",
        ],
      ),
      SupportSubIssue(
        id: "delay_in_disbursement",
        title: "Delay in disbursement",
        solutions: [
          "Sometimes payments may take 24-48hrs to reflect depending on your network.",
        ],
      ),
    ],
  ),
  SupportIssue(
    id: "account_locked",
    title: "Account Locked",
    options: [
      SupportSubIssue(
        id: "too_many_attempts",
        title: "Too many failed login attempts",
        solutions: [
          "Your account may be temporarily locked for security reasons.",
          "Wait 30 minutes and try again, or reset your password.",
        ],
      ),
      SupportSubIssue(
        id: "security_reasons",
        title: "Security reasons",
        solutions: [
          "If your account was locked for suspicious activity, kindly visit the YEA office for verification.",
        ],
      ),
    ],
  ),
  SupportIssue(
    id: "app_crashes",
    title: "App Crashes",
    options: [
      SupportSubIssue(
        id: "crash_startup",
        title: "Crashes on startup",
        solutions: [
          "Make sure your app is updated to the latest version from the Play Store.",
          "Clear the app cache and try again.",
        ],
      ),
      SupportSubIssue(
        id: "crash_timesheet",
        title: "Crashes during timesheet submission",
        solutions: [
          "Check your internet connection before submitting.",
          "If it still crashes, report this via 'Other' so our devs can look into it.",
        ],
      ),
    ],
  ),
];
