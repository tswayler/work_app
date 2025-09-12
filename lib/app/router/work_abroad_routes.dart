import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme_type.dart';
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
      ],
    ),
    GoRoute(
      path: '/work-abroad/search',
      builder: (context, __) => wrapWithModuleTheme(
        context,
        AppThemeType.workAbroad,
        const WorkAbroadSearchScreen(),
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
  ];
}
