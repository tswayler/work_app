import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/theme/app_theme_manager.dart';
import '../core/theme/app_theme_type.dart';
import 'router/app_router.dart';
import '../modules/job_center/providers/connectivity_listener.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the router so the app rebuilds when navigation changes.
    final router = ref.watch(routerProvider);

    // go_router ^15.x: use routeInformationProvider to read the current path
    final routePath = _safePath(
      router.routeInformationProvider.value.uri.path,
    );

    return Builder(
      builder: (context) {
        final currentMode = AdaptiveTheme.of(context).mode;

        final isDark = currentMode == AdaptiveThemeMode.dark ||
            (currentMode == AdaptiveThemeMode.system &&
                MediaQuery.of(context).platformBrightness == Brightness.dark);

        final themeType = _getThemeTypeFromRoute(routePath);
        final lightTheme = AppThemeManager.getLightTheme(themeType);
        final darkTheme = AppThemeManager.getDarkTheme(themeType);

        return ScreenUtilInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp.router
              (
              title: 'Project Alpha',
              routerConfig: router,
              debugShowCheckedModeBanner: false,
              theme: lightTheme,
              darkTheme: darkTheme,
              themeMode: currentMode == AdaptiveThemeMode.light
                  ? ThemeMode.light
                  : currentMode == AdaptiveThemeMode.dark
                  ? ThemeMode.dark
                  : ThemeMode.system,
              builder: EasyLoading.init(
                builder: (context, child) {
                  return ConnectivityListener(
                    child: AnnotatedRegion<SystemUiOverlayStyle>(
                      value: isDark
                          ? SystemUiOverlayStyle.light.copyWith(
                        statusBarColor: Colors.transparent,
                        statusBarIconBrightness: Brightness.light,
                        statusBarBrightness: Brightness.dark,
                      )
                          : SystemUiOverlayStyle.dark.copyWith(
                        statusBarColor: Colors.transparent,
                        statusBarIconBrightness: Brightness.dark,
                        statusBarBrightness: Brightness.light,
                      ),
                      child: Theme(
                        data: isDark ? darkTheme : lightTheme,
                        child: child!,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  String _safePath(String location) {
    if (location.isEmpty) return '/';
    return location.startsWith('/') ? location : '/$location';
  }

  AppThemeType _getThemeTypeFromRoute(String path) {
    if (path.startsWith('/work-abroad') || path.startsWith('/wa')) {
      return AppThemeType.workAbroad;
    }
    if (path.startsWith('/bmu')) {
      return AppThemeType.bmu;
    }
    // Default to Job Center theme (also covers Welcome/Module Selector)
    return AppThemeType.jobCenter;
  }
}
