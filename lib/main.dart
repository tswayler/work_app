import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:adaptive_theme/adaptive_theme.dart';

import 'app/app.dart';
import 'modules/job_center/config/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase init (safe)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, st) {
    // Don’t crash the app if Firebase fails in dev; log for visibility
    // You can surface a toast or report to Crashlytics here if needed.
    // ignore: avoid_print
    print('Firebase init failed: $e\n$st');
  }

  final savedThemeMode = await AdaptiveTheme.getThemeMode();

  runApp(
    ProviderScope(
      child: AdaptiveTheme(
        light: ThemeData.light(), // overridden inside App()
        dark: ThemeData.dark(),   // overridden inside App()
        initial: savedThemeMode ?? AdaptiveThemeMode.system,
        builder: (light, dark) => const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // All theming + router are delegated to App()
    return const App();
  }
}
