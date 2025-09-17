// lib/app/router/bmu_routes.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme_type.dart';
import '../../modules/bmu/pdf/shortlist_letter.dart';
import '../../modules/bmu/pdf/shortlist_letter_preview.dart';
import '../../modules/bmu/presentation/screens/enagagement_letter_screen.dart';
import '../../modules/bmu/presentation/screens/faqs_screen.dart';
import '../../modules/bmu/presentation/screens/issue_chat_screen.dart';
import '../../modules/bmu/presentation/screens/issue_report_screen.dart';
import '../../modules/bmu/presentation/screens/job_screen.dart';
import '../../modules/bmu/presentation/screens/loading_screen.dart';
import '../../modules/bmu/presentation/notification/bmu_notifications_screen.dart';
import '../../modules/bmu/presentation/screens/payment_history_screen.dart';
import '../../modules/bmu/presentation/screens/pdf_viewer_screen.dart';
import '../../modules/bmu/presentation/screens/privacy_policy_screen.dart';
import '../../modules/bmu/presentation/screens/timesheet_history_screen.dart';
import 'route_wrappers.dart';

// BMU Screens
import '../../modules/bmu/presentation/screens/login_screen.dart';
import '../../modules/bmu/presentation/screens/bmu_home_screen.dart' as bmu;
import '../../modules/bmu/presentation/screens/bmu_profile_screen.dart';
import '../../modules/bmu/presentation/screens/otp_screen.dart';
import '../../modules/bmu/models/bmu_user_model.dart';

// Auth provider
import '../../modules/bmu/providers/bmu_auth_provider.dart';

/// ------------------------
/// BMU Routes
/// ------------------------
List<RouteBase> bmuRoutes(ProviderRef ref) {
  return [
    ShellRoute(
      builder: (context, state, child) =>
          wrapWithModuleTheme(context, AppThemeType.bmu, child),
      routes: [
        // 🔹 Auth & onboarding
        GoRoute(
          path: '/bmu/login',
          builder: (_, __) => const LoginScreen(),
          redirect: (context, state) {
            final auth = ref.read(bmuAuthProvider);
            if (auth.isAuthenticated) return '/bmu/home';
            return null;
          },
        ),
        GoRoute(
          path: '/bmu/otp',
          builder: (context, state) {
            final user = state.extra as BmuUser?;
            return user == null ? const LoginScreen() : OTPScreen(user: user);
          },
        ),

        // 🔹 Main Screens
        GoRoute(
          path: '/bmu/home',
          builder: (_, __) => const bmu.BMUHomeScreen(),
          redirect: (context, state) {
            final auth = ref.read(bmuAuthProvider);
            if (!auth.isAuthenticated) return '/bmu/login';
            return null;
          },
        ),
        GoRoute(
          path: '/bmu/profile',
          builder: (_, __) => const BMUProfileScreen(),
          redirect: (context, state) {
            final auth = ref.read(bmuAuthProvider);
            if (!auth.isAuthenticated) return '/bmu/login';
            return null;
          },
        ),
        GoRoute(path: '/bmu/notifications', builder: (_, __) => const BMUNotificationsScreen()),
        GoRoute(path: '/bmu/payment-history', builder: (_, __) => const PaymentHistoryScreen()),
        GoRoute(path: '/bmu/jobs', builder: (_, __) => const JobsScreen()),
        GoRoute(path: '/bmu/view-pdf', builder: (_, __) => const PDFViewerScreen()),
        GoRoute(path: '/bmu/loading', builder: (_, __) => const LoadingScreen()),
        GoRoute(path: '/bmu/timesheet-history', builder: (_, __) => const TimesheetHistoryScreen()),

        // 🔹 Support
        GoRoute(
          path: '/bmu/support/chat',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>;
            final sessionId = extra['sessionId'] as String;
            return IssueChatScreen(sessionId: sessionId);
          },
        ),
        GoRoute(
          path: '/bmu/issue-report',
          builder: (_, __) => const IssueReportScreen(),
        ),

        // 🔹 Info / Legal
        GoRoute(path: '/bmu/faqs', builder: (_, __) => const FAQsScreen()),
        GoRoute(path: '/bmu/privacy-policy', builder: (_, __) => const PrivacyPolicyScreen()),

        // 🔹 PDF Previews
        GoRoute(
          path: '/bmu/shortlist-letter',
          builder: (context, state) {
            final data = state.extra as ShortlistLetterData;
            return ShortlistLetterPreview(data: data);
          },
        ),
        GoRoute(
          path: '/bmu/engagement-letter',
          builder: (_, __) => const EngagementLetterScreen(),
        ),
      ],
    ),
  ];
}
