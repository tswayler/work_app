import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:adaptive_theme/adaptive_theme.dart'; // ⬅️ added
import 'package:work_app/app/router/route_wrappers.dart';

// module theme manager ⬇️
import '../../core/theme/app_theme_manager.dart'; // ⬅️ added
import '../../core/theme/app_theme_type.dart';     // ⬅️ added

// 🟦 Job Center
import '../../modules/job_center/models/job_application.dart';
import '../../modules/job_center/notification/notification_screen.dart';
import '../../modules/job_center/presentation/screens/job_center_login_screen.dart';
import '../../modules/job_center/presentation/screens/loading_screen.dart';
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
import '../../modules/job_center/profile_screens/cv_upload_screen.dart';
import '../../modules/job_center/models/job_model.dart';
import '../../modules/job_center/auth/auth_state_notifier.dart';
import '../../modules/job_center/job_description/job_description_screen.dart';
import '../../modules/job_center/providers/job_provider.dart' show jobByIdProvider;

// 🟨 BMU
import '../../modules/bmu/providers/bmu_auth_provider.dart';
import '../../modules/bmu/models/bmu_user_model.dart';
import '../../modules/bmu/pdf/shortlist_letter.dart';
import '../../modules/bmu/pdf/shortlist_letter_preview.dart';
import '../../modules/bmu/presentation/screens/bmu_home_screen.dart' as bmu;
import '../../modules/bmu/presentation/screens/job_screen.dart';
import '../../modules/bmu/presentation/screens/login_screen.dart';
import '../../modules/bmu/presentation/notification/bmu_notifications_screen.dart';
import '../../modules/bmu/presentation/screens/otp_screen.dart';
import '../../modules/bmu/presentation/screens/payment_history_screen.dart';
import '../../modules/bmu/presentation/screens/bmu_profile_screen.dart';
import '../../modules/bmu/presentation/screens/pdf_viewer_screen.dart' as bmu_pdf;
import '../../modules/bmu/presentation/screens/loading_screen.dart' as bmu_loading;
import '../../modules/bmu/presentation/screens/faqs_screen.dart';
import '../../modules/bmu/presentation/screens/issue_report_screen.dart';
import '../../modules/bmu/presentation/screens/privacy_policy_screen.dart';
import '../../modules/bmu/presentation/screens/timesheet_history_screen.dart';
import '../../modules/bmu/presentation/screens/enagagement_letter_screen.dart';

// 🟥 Work Abroad
import '../../modules/work_abroad/presentation/screens/application_detail_screen.dart';
import '../../modules/work_abroad/models/applied_job.dart';
import '../../modules/work_abroad/presentation/widgets/work_abroad_tab_navigation.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_home_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_recommended_jobs_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_document_upload_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_search_screen.dart';
import '../../modules/work_abroad/presentation/screens/continents_screen.dart';
import '../../modules/work_abroad/presentation/screens/jobs_by_continent_screen.dart';
import '../../modules/work_abroad/presentation/screens/category_screen.dart';
import '../../modules/work_abroad/presentation/screens/jobs_by_category_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_job_details_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_login_screen.dart';
import '../../modules/work_abroad/presentation/screens/registration/step_1_credentials.dart';
import '../../modules/work_abroad/presentation/screens/registration/step_2_job_info.dart';
import '../../modules/work_abroad/presentation/screens/registration/step_3_personal_info.dart';
import '../../modules/work_abroad/presentation/screens/upload_cv_screen.dart';
import '../../modules/work_abroad/presentation/screens/upload_passport_screen.dart';
import '../../modules/work_abroad/presentation/screens/upload_driving_license_screen.dart';
import '../../modules/work_abroad/presentation/screens/edit_profile_screens/edit_step1_personal_info_screen.dart';
import '../../modules/work_abroad/presentation/screens/edit_profile_screens/edit_step_2_job_info.dart';
import '../../modules/work_abroad/presentation/screens/edit_profile_screens/step_3_personal_info.dart';
import '../../modules/work_abroad/presentation/screens/my_applications_screen.dart';

// Shared: entry screens
import '../welcome_screen.dart';
import '../module_selector_screen.dart';
import '../module_splash_screen.dart';

// 🔑 Keys so we can push pages above the Job Center tabs shell
final _rootKey = GlobalKey<NavigatorState>();
final _jcShellKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    debugLogDiagnostics: true,

    // 🔐 Centralized redirect (BMU guard)
    redirect: (context, state) {
      final loc = state.matchedLocation;

      // Allow all non-BMU routes
      final isBmu = loc.startsWith('/bmu');
      if (!isBmu) return null;

      // Allowlisted BMU auth routes
      final isAuthRoute = loc == '/bmu/login' ||
          loc == '/bmu/signup' ||
          loc == '/bmu/otp' ||
          loc == '/bmu/onboarding';

      final isLoggedIn = ref.read(bmuAuthProvider).isAuthenticated;

      if (!isLoggedIn && !isAuthRoute) return '/bmu/login';
      if (isLoggedIn && isAuthRoute) return '/bmu/home';
      return null;
    },

    routes: [
      // ─────────────── App Root & Selector ───────────────
      GoRoute(path: '/', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/modules', builder: (_, __) => const ModuleSelectorScreen()),

      // ─────────────── Module Splash ───────────────
      GoRoute(
        path: '/splash/:moduleKey',
        name: 'moduleSplash',
        builder: (context, state) {
          final moduleKey = state.pathParameters['moduleKey']!;
          return ModuleSplashScreen(moduleKey: moduleKey);
        },
      ),

      // ─────────────── Job Center (tab shell via ShellRoute) ───────────────
      ShellRoute(
        navigatorKey: _jcShellKey,
        builder: (context, state, child) =>
            _wrapWithModuleTheme(context, AppThemeType.jobCenter,
              BottomTabNavigation(child: child),
            ),
        routes: [
          GoRoute(
            path: '/jc/home',
            builder: (context, state) => _wrapWithModuleTheme(
              context,
              AppThemeType.jobCenter,
              const jobcenter.HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/jc/jobs',
            builder: (context, state) => _wrapWithModuleTheme(
              context,
              AppThemeType.jobCenter,
              const JobRecommendationScreen(),
            ),
          ),
          GoRoute(
            path: '/jc/profile',
            builder: (context, state) {
              final auth = ref.read(authStateProvider);
              return _wrapWithModuleTheme(
                context,
                AppThemeType.jobCenter,
                auth == AuthStatus.guest
                    ? const GuestProfileScreen()
                    : const UserProfileScreen(),
              );
            },
          ),
        ],
      ),

// Back-compat redirects
      GoRoute(path: '/jobcenter/dashboard/home', redirect: (_, __) => '/jc/home'),
      GoRoute(path: '/jobcenter/dashboard/jobs', redirect: (_, __) => '/jc/jobs'),
      GoRoute(path: '/jobcenter/dashboard/profile', redirect: (_, __) => '/jc/profile'),

// JC extra routes (all wrapped in JobCenterTheme)
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/jobcenter/category/:categoryName',
        builder: (context, state) {
          final categoryName = state.pathParameters['categoryName']!;
          return _wrapWithModuleTheme(
            context,
            AppThemeType.jobCenter,
            JobCategoryScreen(categoryName: categoryName),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/job-center/loading',
        builder: (context, state) {
          final msg  = state.uri.queryParameters['msg'] ?? 'Please wait...';
          final next = state.uri.queryParameters['next'] ?? '/jc/home';
          return _wrapWithModuleTheme(
            context,
            AppThemeType.jobCenter,
            LoadingScreen(
              message: msg,
              nextRoute: next,
              minDisplay: const Duration(milliseconds: 800),
            ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/jobcenter/upload-cv',
        builder: (context, state) => _wrapWithModuleTheme(
          context,
          AppThemeType.jobCenter,
          const CVUploadScreen(),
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
        parentNavigatorKey: _rootKey,
        path: '/jobcenter/profile-setup',
        builder: (context, state) => _wrapWithModuleTheme(
          context,
          AppThemeType.jobCenter,
          const ProfileSetupScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/jobcenter/view-pdf',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return _wrapWithModuleTheme(
            context,
            AppThemeType.jobCenter,
            jobcenter_pdf.PDFViewerScreen(pdfPath: extra['pdfPath']),
          );
        },
      ),

// ✅ Job Details (named)
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/jobcenter/job/:jobId',
        name: 'jobcenter-job-details',
        builder: (context, state) {
          final jobId = state.pathParameters['jobId']!;
          final Job? job = state.extra is Job
              ? state.extra as Job
              : ref.read(jobByIdProvider(jobId));

          if (job == null) {
            return _wrapWithModuleTheme(
              context,
              AppThemeType.jobCenter,
              Scaffold(
                appBar: AppBar(title: const Text('Job Details')),
                body: const Center(child: Text('Job not found')),
              ),
            );
          }

          return _wrapWithModuleTheme(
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


// ✅ Apply
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/jobcenter/apply/:jobId',
        name: 'jobcenter-apply',
        builder: (context, state) {
          final jobId = state.pathParameters['jobId']!;
          return _wrapWithModuleTheme(
            context,
            AppThemeType.jobCenter,
            ApplyScreen(jobId: jobId),
          );
        },
      ),
      GoRoute(
        path: '/jc/notifications',
        builder: (context, state) => _wrapWithModuleTheme(
          context,
          AppThemeType.jobCenter,
          const NotificationsScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/jobcenter/login',
        name: 'jobcenter-login',
        builder: (context, state) {
          return _wrapWithModuleTheme(
            context,
            AppThemeType.jobCenter,
            const JobCenterLoginScreen(),
          );
        },
      ),



      // ─────────────── BMU (auth via global redirect) ───────────────
      ShellRoute(
        builder: (context, state, child) =>
            _wrapWithModuleTheme(context, AppThemeType.bmu, child),
        routes: [
          // Auth & onboarding
          GoRoute(path: '/bmu/login', builder: (_, __) => const LoginScreen()),
          GoRoute(
            path: '/bmu/otp',
            builder: (context, state) {
              final user = state.extra as BmuUser?;
              return user == null ? const LoginScreen() : OTPScreen(user: user);
            },
          ),

          // Main
          GoRoute(path: '/bmu/home', builder: (_, __) => const bmu.BMUHomeScreen()),
          GoRoute(path: '/bmu/profile', builder: (_, __) => const BMUProfileScreen()),
          GoRoute(path: '/bmu/notifications', builder: (_, __) => const BMUNotificationsScreen()),
          GoRoute(path: '/bmu/payment-history', builder: (_, __) => const PaymentHistoryScreen()),
          GoRoute(path: '/bmu/jobs', builder: (_, __) => const JobsScreen()),
          GoRoute(path: '/bmu/view-pdf', builder: (_, __) => const bmu_pdf.PDFViewerScreen()),
          GoRoute(path: '/bmu/loading', builder: (_, __) => const bmu_loading.LoadingScreen()),
          GoRoute(path: '/bmu/timesheet-history', builder: (_, __) => const TimesheetHistoryScreen()),
          GoRoute(path: '/bmu/report-issue', builder: (_, __) => const IssueReportScreen()),
          GoRoute(path: '/bmu/faqs', builder: (_, __) => const FAQsScreen()),
          GoRoute(path: '/bmu/privacy-policy', builder: (_, __) => const PrivacyPolicyScreen()),

          // PDF preview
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

      // ─────────────── Work Abroad (tab shell via ShellRoute) ───────────────
      ShellRoute(
        builder: (context, state, child) =>
            _wrapWithModuleTheme(
              context,
              AppThemeType.workAbroad,
              WorkAbroadBottomTabNavigation(child: child),
            ),
        routes: [
          GoRoute(path: '/wa/home', builder: (_, __) => const WorkAbroadHomeScreen()),
          GoRoute(path: '/wa/jobs', builder: (_, __) => const WorkAbroadRecommendedJobsScreen()),
          GoRoute(path: '/work-abroad/home', builder: (_, __) => const WorkAbroadHomeScreen()),
          GoRoute(path: '/work-abroad/jobs', builder: (_, __) => const WorkAbroadRecommendedJobsScreen()),
          GoRoute(
            path: '/work-abroad/upload-docs',
            builder: (context, state) => const WorkAbroadDocumentUploadScreen(),
          ),
        ],
      ),

      // Work Abroad: other themed screens (no bottom tabs) — wrap to keep WA branding
      GoRoute(
        path: '/work-abroad/search',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const WorkAbroadSearchScreen(),
        ),
      ),
      GoRoute(
        path: '/work-abroad/continents',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const ContinentsScreen(),
        ),
      ),
      GoRoute(
        path: '/work-abroad/continent/:continentId/:continentName',
        name: 'jobs-by-continent',
        builder: (context, state) {
          final continentId = int.parse(state.pathParameters['continentId']!);
          final continentName = state.pathParameters['continentName']!;
          return _wrapWithModuleTheme(
            context,
            AppThemeType.workAbroad,
            JobsByContinentScreen(continentId: continentId, continentName: continentName),
          );
        },
      ),
      GoRoute(
        path: '/work-abroad/categories',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const WorkAbroadCategoryScreen(),
        ),
      ),
      GoRoute(
        path: '/work-abroad/job/:jobId',
        name: 'work-abroad-job-details',
        builder: (context, state) {
          final jobId = state.pathParameters['jobId']!;
          return _wrapWithModuleTheme(
            context,
            AppThemeType.workAbroad,
            WorkAbroadJobDetailsScreen(jobId: jobId),
          );
        },
      ),
      GoRoute(
        path: '/work-abroad/login',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const WorkAbroadLoginScreen(),
        ),
      ),
      GoRoute(
        path: '/work-abroad/registration',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const Step1CredentialsScreen(),
        ),
      ),
      GoRoute(
        path: '/register/job-info',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const Step2JobInfoScreen(),
        ),
      ),
      GoRoute(
        path: '/register/personal-info',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const Step3PersonalInfoScreen(),
        ),
      ),
      GoRoute(
        path: '/work-abroad/my-applications',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const WorkAbroadApplicationsScreen(),
        ),
      ),
      GoRoute(
        path: '/edit-profile/personal-info',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const EditStep1PersonalInfoScreen(),
        ),
      ),
      GoRoute(
        path: '/edit-profile/job-info',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const EditStep2JobInfoScreen(),
        ),
      ),
      GoRoute(
        path: '/edit-profile/additional-info',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const EditStep3AdditionalInfoScreen(),
        ),
      ),
      GoRoute(
        path: '/upload/cv',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const UploadCVScreen(),
        ),
      ),
      GoRoute(
        path: '/upload/passport',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const UploadPassportScreen(),
        ),
      ),
      GoRoute(
        path: '/upload/driving-license',
        builder: (context, __) => _wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          const UploadDrivingLicenseScreen(),
        ),
      ),
      GoRoute(
        path: '/work-abroad/jobs/category/:id',
        builder: (context, state) {
          final categoryId = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          final categoryName = state.uri.queryParameters['name'] ?? 'Category';
          return _wrapWithModuleTheme(
            context,
            AppThemeType.workAbroad,
            JobsByCategoryScreen(categoryId: categoryId, categoryName: categoryName),
          );
        },
      ),
      GoRoute(
        path: '/work-abroad/application-details',
        builder: (context, state) {
          final job = state.extra as AppliedJob;
          return _wrapWithModuleTheme(
            context,
            AppThemeType.workAbroad,
            ApplicationDetailScreen(application: job),
          );
        },
      ),
    ],
  );
});

/// Wraps a subtree in the correct module theme while respecting AdaptiveTheme light/dark.
Widget _wrapWithModuleTheme(BuildContext context, AppThemeType module, Widget child) {
  final mode = AdaptiveTheme.of(context).mode;
  final isDark = mode == AdaptiveThemeMode.dark ||
      (mode == AdaptiveThemeMode.system &&
          MediaQuery.of(context).platformBrightness == Brightness.dark);

  final theme = isDark
      ? AppThemeManager.getDarkTheme(module)
      : AppThemeManager.getLightTheme(module);

  return Theme(data: theme, child: child);
}
