import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_transitions/go_transitions.dart'; // ✅ NEW

import '../../core/theme/app_theme_type.dart';
import '../../modules/job_center/models/job_application.dart';
import 'route_wrappers.dart';

// Job Center core
import '../../modules/job_center/notification/notification_screen.dart';
import '../../modules/job_center/presentation/screens/job_center_login_screen.dart';
import '../../modules/job_center/presentation/screens/home_screen.dart' as jobcenter;
import '../../modules/job_center/presentation/screens/job_category_screen.dart';
import '../../modules/job_center/presentation/screens/pdf_viewer_screen.dart' as jobcenter_pdf;
import '../../modules/job_center/presentation/screens/profile_set_up_screen.dart';
import '../../modules/job_center/presentation/screens/apply_screen.dart';
import '../../modules/job_center/presentation/screens/job_receipt_screen.dart';
import '../../modules/job_center/presentation/screens/job_recommendation_screen.dart';
import '../../modules/job_center/presentation/screens/guest_profile_screen.dart';
import '../../modules/job_center/presentation/screens/user_profile_screen.dart';
import '../../modules/job_center/presentation/widgets/bottom_tab_navigation.dart';
import '../../modules/job_center/models/job_model.dart';
import '../../modules/job_center/auth/auth_state_notifier.dart';
import '../../modules/job_center/job_description/job_description_screen.dart';
import '../../modules/job_center/providers/job_provider.dart' show jobByIdProvider;

// Job Center profile sub-screens
import '../../modules/job_center/profile_screens/about_me_screen.dart';
import '../../modules/job_center/profile_screens/cv_upload_screen.dart';
import '../../modules/job_center/profile_screens/helpful_support_screen.dart';
import '../../modules/job_center/profile_screens/job_application_screen.dart';
import '../../modules/job_center/profile_screens/privacy_policy_screen.dart';
import '../../modules/job_center/profile_screens/saved_jobs_screen.dart';
import '../../modules/job_center/profile_screens/settings_screen.dart';

// User provider
import '../../modules/job_center/providers/user_provider.dart';

/// Keep track of the previously visited **tab** index so we can choose a slide direction.
int _lastTabIndex = 0;

/// Small helper that returns a pageBuilder which slides **left** when moving forward,
/// and **right** when moving backward between the 3 main tabs.
/// Uses go_transitions' fluent API and returns a Page via its builder(context, state).
GoRouterPageBuilder _slidingTabPageBuilder({
  required int tabIndex,
  required Widget Function(BuildContext ctx) buildChild,
}) {
  return (context, state) {
    final forward = tabIndex > _lastTabIndex;
    _lastTabIndex = tabIndex;

    // Choose the direction (you can tweak ".withFade" if you want only slide).
    final transition = (forward
        ? GoTransitions.slide.toLeft
        : GoTransitions.slide.toRight)
        .withFade;

    // Build a GoRouterPageBuilder from the transition, then INVOKE it to get a Page.
    final builder = transition.build(
      builder: (_, __) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        buildChild(context),
      ),
    );
    return builder(context, state);
  };
}

List<RouteBase> jobCenterRoutes(
    ProviderRef ref,
    GlobalKey<NavigatorState> rootKey,
    GlobalKey<NavigatorState> shellKey,
    ) {
  return [
    // ─────────────── Shell (Bottom Tabs) ───────────────
    ShellRoute(
      navigatorKey: shellKey,
      builder: (context, state, child) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        BottomTabNavigation(child: child),
      ),
      routes: [
        // /jc/home  (tab index 0)
        GoRoute(
          path: '/jc/home',
          // Use pageBuilder (NOT builder) so we can return a Page with transition
          pageBuilder: _slidingTabPageBuilder(
            tabIndex: 0,
            buildChild: (_) => const jobcenter.HomeScreen(),
          ),
        ),
        // /jc/jobs  (tab index 1)
        GoRoute(
          path: '/jc/jobs',
          pageBuilder: _slidingTabPageBuilder(
            tabIndex: 1,
            buildChild: (_) => const JobRecommendationScreen(),
          ),
        ),
        // /jc/profile  (tab index 2)
        GoRoute(
          path: '/jc/profile',
          pageBuilder: (context, state) {
            final auth = ref.read(authStateProvider);
            return _slidingTabPageBuilder(
              tabIndex: 2,
              buildChild: (_) =>
              auth == AuthStatus.guest ? const GuestProfileScreen() : const UserProfileScreen(),
            )(context, state);
          },
        ),
      ],
    ),

    // ─────────────── Backward Compatibility ───────────────
    GoRoute(path: '/jobcenter/dashboard/home', redirect: (_, __) => '/jc/home'),
    GoRoute(path: '/jobcenter/dashboard/jobs', redirect: (_, __) => '/jc/jobs'),
    GoRoute(path: '/jobcenter/dashboard/profile', redirect: (_, __) => '/jc/profile'),

    // ─────────────── Extra Job Center Routes ───────────────
    GoRoute(
      parentNavigatorKey: rootKey,
      path: '/jobcenter/category/:categoryName',
      builder: (context, state) {
        final categoryName = state.pathParameters['categoryName']!;
        return wrapWithModuleTheme(
          context,
          AppThemeType.jobCenter,
          JobCategoryScreen(categoryName: categoryName),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootKey,
      path: '/jobcenter/upload-cv',
      builder: (context, state) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        const CVUploadScreen(),
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootKey,
      path: '/jobcenter/view-pdf',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return wrapWithModuleTheme(
          context,
          AppThemeType.jobCenter,
          jobcenter_pdf.PDFViewerScreen(pdfPath: extra['pdfPath']),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootKey,
      path: '/jobcenter/profile-setup',
      builder: (context, state) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        const ProfileSetupScreen(),
      ),
    ),
    GoRoute(
      path: '/jobcenter/job-receipt',
      name: 'job-receipt',
      builder: (context, state) {
        final application = state.extra as JobApplication;
        return wrapWithModuleTheme(
          context,
          AppThemeType.jobCenter,
          JobReceiptScreen(application: application),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootKey,
      path: '/jobcenter/job/:jobId',
      name: 'jobcenter-job-details',
      builder: (context, state) {
        final jobId = state.pathParameters['jobId']!;
        final Job? job = state.extra is Job
            ? state.extra as Job
            : ref.read(jobByIdProvider(jobId));

        if (job == null) {
          return wrapWithModuleTheme(
            context,
            AppThemeType.jobCenter,
            const Scaffold(body: Center(child: Text('Job not found'))),
          );
        }

        return wrapWithModuleTheme(
          context,
          AppThemeType.jobCenter,
          JobDescriptionScreen(
            jobId: job.id,
            jobTitle: job.title,
            companyName: job.companyName,
            location: job.location,
            salary: job.salary,
            highlights: job.highlights,
            jobDescription: job.jobDescription,
            benefits: job.benefits,
            requirements: job.requirements,
            datePosted: job.datePosted,
            expirationDate: job.expirationDate,
            category: job.category,
          ),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootKey,
      path: '/jobcenter/apply/:jobId',
      name: 'jobcenter-apply',
      builder: (context, state) {
        final jobId = state.pathParameters['jobId']!;
        return wrapWithModuleTheme(
          context,
          AppThemeType.jobCenter,
          ApplyScreen(jobId: jobId),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootKey,
      path: '/jobcenter/login',
      name: 'jobcenter-login',
      builder: (context, state) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        const JobCenterLoginScreen(),
      ),
    ),
    GoRoute(
      path: '/jc/notifications',
      builder: (context, state) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        const NotificationsScreen(),
      ),
    ),

    // ─────────────── Profile Sub-Routes ───────────────
    GoRoute(
      path: '/jobcenter/about-me',
      builder: (context, state) {
        final userAsync = ref.read(userProvider);
        return userAsync.when(
          data: (user) => wrapWithModuleTheme(
            context,
            AppThemeType.jobCenter,
            AboutMeScreen(user: user),
          ),
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (err, _) => Scaffold(
            body: Center(child: Text('Error loading user: $err')),
          ),
        );
      },
    ),
    GoRoute(
      path: '/jobcenter/settings',
      builder: (context, state) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        const SettingsScreen(),
      ),
    ),
    GoRoute(
      path: '/jobcenter/saved-jobs',
      builder: (context, state) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        const SavedJobsScreen(),
      ),
    ),
    GoRoute(
      path: '/jobcenter/applications',
      builder: (context, state) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        const JobApplicationsScreen(),
      ),
    ),
    GoRoute(
      path: '/jobcenter/privacy-policy',
      builder: (context, state) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        const PrivacyPolicyScreen(),
      ),
    ),
    GoRoute(
      path: '/jobcenter/help-support',
      builder: (context, state) => wrapWithModuleTheme(
        context,
        AppThemeType.jobCenter,
        const HelpSupportScreen(),
      ),
    ),
  ];
}
