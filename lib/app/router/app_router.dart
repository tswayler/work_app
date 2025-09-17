// lib/app/router/router_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'shared_routes.dart';
import 'job_center_routes.dart';
import 'bmu_routes.dart';
import 'work_abroad_routes.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _jcShellKey = GlobalKey<NavigatorState>();

// lib/app/router/router_provider.dart
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      ...sharedRoutes,
      ...jobCenterRoutes(ref, _rootKey, _jcShellKey),
      ...bmuRoutes(ref), // ✅ now works
      ...workAbroadRoutes(),
    ],
  );
});

