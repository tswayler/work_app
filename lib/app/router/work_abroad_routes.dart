// lib/app/router/work_abroad_routes.dart
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme_type.dart';

// 🧱 MODELS
import '../../modules/work_abroad/models/applied_job.dart';
import '../../modules/work_abroad/models/guide_post.dart';
import '../../modules/work_abroad/models/jobs/work_abroad_job_model.dart';

// 🧭 SCREENS (aliased to avoid name collisions between list + detail screens)
import '../../modules/work_abroad/presentation/screens/application_detail_screen.dart';
import '../../modules/work_abroad/presentation/screens/category_screen.dart' as cat; // WorkAbroadCategoryScreen
import '../../modules/work_abroad/presentation/screens/continents_screen.dart' as cont; // ContinentsScreen

import '../../modules/work_abroad/presentation/screens/jobs_by_category_screen.dart';
import '../../modules/work_abroad/presentation/screens/jobs_by_continent_screen.dart' as jcon; // JobsByContinentScreen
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
import '../../modules/work_abroad/presentation/screens/work_abroad_guide_article_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_login_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_privacy_policy_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_support_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_home_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_guide_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_search_screen.dart';
import '../../modules/work_abroad/presentation/screens/work_abroad_job_details_screen.dart';
import '../../modules/work_abroad/presentation/screens/edit_profile_screens/edit_step1_personal_info_screen.dart';
import '../../modules/work_abroad/presentation/screens/edit_profile_screens/edit_step_2_job_info.dart';
import '../../modules/work_abroad/presentation/screens/edit_profile_screens/step_3_personal_info.dart';

// 🧩 WIDGETS & WRAPPERS
import '../../modules/work_abroad/presentation/widgets/work_abroad_tab_navigation.dart';
import 'route_wrappers.dart';

List<RouteBase> workAbroadRoutes() {
  return [
    // ──────────────────────────────────────────────
    // 🏠 SHELL WITH BOTTOM TAB NAVIGATION
    // ──────────────────────────────────────────────
    ShellRoute(
      builder: (context, state, child) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        WorkAbroadBottomTabNavigation(child: child),
      ),
      routes: [
        GoRoute(
          path: '/wa/home',
          builder: (_, __) => const WorkAbroadHomeScreen(),
        ),
        GoRoute(
          path: '/wa/guide',
          builder: (_, __) => const WorkAbroadGuideScreen(),
        ),
        GoRoute(
          path: '/work-abroad/home',
          builder: (_, __) => const WorkAbroadHomeScreen(),
        ),
        GoRoute(
          path: '/work-abroad/guide',
          builder: (_, __) => const WorkAbroadGuideScreen(),
        ),
        GoRoute(
          path: '/work-abroad/upload-docs',
          builder: (_, __) => const WorkAbroadDocumentUploadScreen(),
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // 🔍 SEARCH
    // ──────────────────────────────────────────────
    GoRoute(
      path: '/work-abroad/search',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const WorkAbroadSearchScreen(),
      ),
    ),

    // ──────────────────────────────────────────────
    // 🌍 CONTINENTS + JOBS BY CONTINENT
    // ──────────────────────────────────────────────
    GoRoute(
      path: '/work-abroad/continents',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const cont.ContinentsScreen(),
      ),
    ),
    GoRoute(
      path: '/work-abroad/jobs/continent/:id',
      name: 'work-abroad-jobs-by-continent',
      builder: (context, state) {
        final continentId = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
        final continentName = state.uri.queryParameters['name'] ?? 'Continent';
        return wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          jcon.JobsByContinentScreen(
            continentId: continentId,
            continentName: continentName,
          ),
        );
      },
    ),

    // ──────────────────────────────────────────────
    // 📂 CATEGORIES + JOBS BY CATEGORY
    // ──────────────────────────────────────────────
    GoRoute(
      path: '/work-abroad/categories',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const cat.WorkAbroadCategoryScreen(),
      ),
    ),
    GoRoute(
      path: '/work-abroad/jobs/category/:id',
      name: 'work-abroad-jobs-by-category',
      builder: (context, state) {
        final categoryId = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
        final categoryName = state.uri.queryParameters['name'] ?? 'Category';
        return wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          JobsByCategoryScreen(
            categoryId: categoryId,
            categoryName: categoryName,
          ),
        );
      },
    ),

    // ──────────────────────────────────────────────
    // 💼 JOB DETAILS
    // ──────────────────────────────────────────────
    GoRoute(
      path: '/work-abroad/job/:jobId',
      name: 'work-abroad-job-details',
      builder: (context, state) {
        final jobId = int.tryParse(state.pathParameters['jobId'] ?? '') ?? 0;
        final job = state.extra is WorkAbroadJobModel
            ? state.extra as WorkAbroadJobModel
            : null;
        return wrapWithModuleTheme(
          context,
          AppThemeType.workAbroad,
          WorkAbroadJobDetailsScreen(
            jobId: jobId,
            initialJob: job,
          ),
        );
      },
    ),

    // ──────────────────────────────────────────────
    // 👤 AUTH & REGISTRATION
    // ──────────────────────────────────────────────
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

    // ──────────────────────────────────────────────
    // 📄 PROFILE & APPLICATIONS
    // ──────────────────────────────────────────────
    GoRoute(
      path: '/work-abroad/my-applications',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const MyApplicationsScreen(),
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

    // ──────────────────────────────────────────────
    // 📤 UPLOADS
    // ──────────────────────────────────────────────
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

    // ──────────────────────────────────────────────
    // 💬 APPLICATION DETAILS
    // ──────────────────────────────────────────────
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

    // ──────────────────────────────────────────────
    // 🖼️ FULL IMAGE VIEWER
    // ──────────────────────────────────────────────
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

    // ──────────────────────────────────────────────
    // 💾 SAVED JOBS
    // ──────────────────────────────────────────────
    GoRoute(
      path: '/work-abroad/saved-jobs',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const SavedJobsScreen(),
      ),
    ),

    // ──────────────────────────────────────────────
    // 📘 FAQ / PRIVACY / SUPPORT
    // ──────────────────────────────────────────────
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

    // ──────────────────────────────────────────────
    // 📰 GUIDE ARTICLES
    // ──────────────────────────────────────────────
    GoRoute(
      path: '/work-abroad/guide/article/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        final extra = state.extra;
        return WorkAbroadGuideArticleScreen(
          id: id,
          initial: extra is GuidePost ? extra : null,
        );
      },
    ),
  ];
}
