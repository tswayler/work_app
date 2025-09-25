import 'package:go_router/go_router.dart';
import '../welcome_screen.dart';
import '../module_selector_screen.dart';
import '../module_splash_screen.dart';

List<GoRoute> sharedRoutes = [
  GoRoute(path: '/', builder: (_, __) => const WelcomeScreen()),
  GoRoute(path: '/modules', builder: (_, __) => const ModuleSelectorScreen()),
  GoRoute(
    path: '/splash/:moduleKey',
    name: 'moduleSplash',
    builder: (context, state) {
      final moduleKey = state.pathParameters['moduleKey']!;
      return ModuleSplashScreen(moduleKey: moduleKey);
    },
  ),
];
