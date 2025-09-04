import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_state_notifier.dart';
import '../../theme/job_center_colors.dart';

class BottomTabNavigation extends ConsumerWidget {
  final Widget child;

  const BottomTabNavigation({super.key, required this.child});

  static final List<String> _routes = [
    '/jobcenter/dashboard/home',
    '/jobcenter/dashboard/jobs',
    '/jobcenter/dashboard/profile',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final authStatus = ref.watch(authStateProvider);

    int currentIndex = _routes.indexWhere((r) => location.startsWith(r));
    if (currentIndex == -1) currentIndex = 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          context.go(_routes[index]);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.house),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.briefcase),
            label: 'Jobs',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.user),
            label: 'Profile',
          ),
        ],
        selectedItemColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkPrimary
            : AppColors.primary,
        unselectedItemColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkMutedText
            : AppColors.mutedText,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBackground
            : AppColors.surface,
      ),
    );
  }
}
