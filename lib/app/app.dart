import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'router/app_router.dart';
import '../modules/job_center/providers/connectivity_listener.dart';
import '../modules/work_abroad/theme/work_abroad_theme.dart'; // ✅ import your theme

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    final currentMode = AdaptiveTheme.of(context).mode;

    final isDark = currentMode == AdaptiveThemeMode.dark ||
        (currentMode == AdaptiveThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          title: 'Project Alpha',
          routerConfig: router,
          debugShowCheckedModeBanner: false,

          // ✅ Attach your WorkAbroadTheme here
          theme: WorkAbroadTheme.lightTheme,
          darkTheme: WorkAbroadTheme.darkTheme,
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
                  child: child!,
                ),
              );
            },
          ),
        );
      },
    );
  }
}
