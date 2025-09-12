import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme_type.dart';
import 'route_wrappers.dart';

// BMU Screens
import '../../modules/bmu/presentation/screens/login_screen.dart';
import '../../modules/bmu/presentation/screens/bmu_home_screen.dart' as bmu;
import '../../modules/bmu/presentation/screens/bmu_profile_screen.dart';
import '../../modules/bmu/presentation/screens/otp_screen.dart';
import '../../modules/bmu/models/bmu_user_model.dart';

List<RouteBase> bmuRoutes() {
  return [
    ShellRoute(
      builder: (context, state, child) =>
          wrapWithModuleTheme(context, AppThemeType.bmu, child),
      routes: [
        GoRoute(path: '/bmu/login', builder: (_, __) => const LoginScreen()),
        GoRoute(
          path: '/bmu/otp',
          builder: (context, state) {
            final user = state.extra as BmuUser?;
            return user == null ? const LoginScreen() : OTPScreen(user: user);
          },
        ),
        GoRoute(path: '/bmu/home', builder: (_, __) => const bmu.BMUHomeScreen()),
        GoRoute(path: '/bmu/profile', builder: (_, __) => const BMUProfileScreen()),
        // Add more BMU routes (notifications, jobs, payment history etc.)
      ],
    ),
  ];
}
