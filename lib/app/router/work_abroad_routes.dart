import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme_type.dart';
import '../../modules/work_abroad/models/applied_job.dart';
import '../../modules/work_abroad/presentation/screens/application_detail_screen.dart';
import '../../modules/work_abroad/presentation/screens/category_screen.dart';
import '../../modules/work_abroad/presentation/screens/continents_screen.dart';
import '../../modules/work_abroad/presentation/screens/edit_profile_screens/edit_step1_personal_info_screen.dart';
import '../../modules/work_abroad/presentation/screens/edit_profile_screens/edit_step_2_job_info.dart';
import '../../modules/work_abroad/presentation/screens/edit_profile_screens/step_3_personal_info.dart';
import '../../modules/work_abroad/presentation/screens/jobs_by_category_screen.dart';
import '../../modules/work_abroad/presentation/screens/jobs_by_continent_screen.dart';
import '../../modules/work_abroad/presentation/screens/my_applications_screen.dart';
import '../../modules/work_abroad/presentation/screens/registration/step_1_credentials.dart';
import '../../modules/work_abroad/presentation/screens/registration/step_2_job_info.dart';
import '../../modules/work_abroad/presentation/screens/registration/step_3_personal_info.dart';
import '../../modules/work_abroad/presentation/screens/upload_cv_screen.dart';
import '../../modules/work_abroad/presentation/screens/upload_driving_license_screen.dart';
import '../../modules/work_abroad/presentation/screens/upload_passport_screen.dart';
import '../../modules/work_abroad/presentation/screens/wordk_abroad_saved_jobs_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_document_upload_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_faq_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_full_size_image_view.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_login_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_privacy_policy_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_support_screen.dart';
import 'route_wrappers.dart';

// Work Abroad Screens
import '../../modules/work_abroad/presentation/widgets/work_abroad_tab_navigation.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_home_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_recommended_jobs_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_search_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_job_details_screen.dart';

List<RouteBase> workAbroadRoutes() {
  return [
    ShellRoute(
      builder: (context, state, child) =>
          wrapWithModuleTheme(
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
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const WorkAbroadSearchScreen(),
      ),
    ),
    GoRoute(
      path: '/work-abroad/continents',
      builder: (context, __) => wrapWithModuleTheme(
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
        return wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          JobsByContinentScreen(continentId: continentId, continentName: continentName),
        );
      },
    ),
    GoRoute(
      path: '/work-abroad/categories',
      builder: (context, __) => wrapWithModuleTheme(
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
        return wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          WorkAbroadJobDetailsScreen(jobId: jobId),
        );
      },
    ),
    GoRoute(
      path: '/work-abroad/login',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const WorkAbroadLoginScreen(),
      ),
    ),
    GoRoute(
      path: '/work-abroad/registration',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const Step1CredentialsScreen(),
      ),
    ),
    GoRoute(
      path: '/register/job-info',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const Step2JobInfoScreen(),
      ),
    ),
    GoRoute(
      path: '/register/personal-info',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const Step3PersonalInfoScreen(),
      ),
    ),
    GoRoute(
      path: '/work-abroad/my-applications',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const WorkAbroadApplicationsScreen(),
      ),
    ),
    GoRoute(
      path: '/edit-profile/personal-info',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const EditStep1PersonalInfoScreen(),
      ),
    ),
    GoRoute(
      path: '/edit-profile/job-info',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const EditStep2JobInfoScreen(),
      ),
    ),
    GoRoute(
      path: '/edit-profile/additional-info',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const EditStep3AdditionalInfoScreen(),
      ),
    ),
    GoRoute(
      path: '/upload/cv',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const UploadCVScreen(),
      ),
    ),
    GoRoute(
      path: '/upload/passport',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const UploadPassportScreen(),
      ),
    ),
    GoRoute(
      path: '/upload/driving-license',
      builder: (context, __) => wrapWithModuleTheme(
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
        return wrapWithModuleTheme(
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
        return wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          ApplicationDetailScreen(application: job),
        );
      },
    ),
    GoRoute(
      path: '/work-abroad/full-images',
      name: 'work-abroad-full-images',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final images = extra['images'] as List<String>;
        final initialIndex = extra['initialIndex'] as int;

        return wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          WorkAbroadFullSizeImageView(
            imageUrls: images,
            initialIndex: initialIndex,
          ),
        );
      },
    ),

    GoRoute(
      path: '/work-abroad/saved-jobs',
      builder: (context, state) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const SavedJobsScreen(),
      ),
    ),

    GoRoute(
      path: '/work-abroad/faq',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const WorkAbroadFaqScreen(),
      ),
    ),
    GoRoute(
      path: '/work-abroad/privacy',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const WorkAbroadPrivacyPolicyScreen(),
      ),
    ),
    GoRoute(
      path: '/work-abroad/support',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const WorkAbroadSupportScreen(),
      ),
    ),



  ];
}
