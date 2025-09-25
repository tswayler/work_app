// lib/modules/job_center/presentation/screens/guest_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_provider.dart';
import '../../providers/auth_provider.dart'; // ✅ unified Job Center auth provider

class GuestProfileScreen extends ConsumerWidget {
  const GuestProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 🔹 Transparent status bar
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
      Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
      statusBarBrightness:
      Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
    ));

    final authState = ref.watch(jobCenterAuthProvider);

    // Case 1: Still hydrating
    if (!authState.hydrated) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Case 2: Already authenticated → redirect to profile
    if (authState.isAuthenticated && authState.user != null) {
      Future.microtask(() => context.go('/jc/profile'));
      return const SizedBox.shrink();
    }

    // Case 3: Show guest screen
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // 🔹 Full gradient background
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  cs.primary,
                  cs.primary.withOpacity(0.85),
                  cs.primary.withOpacity(0.65),
                  cs.surface,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.3, 0.6, 1.0],
              ),
            ),
          ),

          // 🔹 Foreground content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 32),
                const CircleAvatar(
                  radius: 46,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.account_circle,
                      size: 92, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  "Guest User",
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cs.onPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Log in to personalize your profile",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onPrimary.withOpacity(0.9),
                  ),
                ),
                const Spacer(),

                // Floating card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 30),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Sign in to unlock the full experience",
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _featureItem(LucideIcons.heart, "Save favorite jobs", theme),
                      _featureItem(LucideIcons.send, "Apply directly from the app", theme),
                      _featureItem(LucideIcons.chartBar, "Track your applications", theme),
                      _featureItem(LucideIcons.userCog, "Manage your profile and CVs", theme),
                      _featureItem(LucideIcons.sparkles, "Get personalized recommendations", theme),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => context.push('/job-center/login'),
                          style: FilledButton.styleFrom(
                            backgroundColor: cs.primary,
                            foregroundColor: cs.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Log In to Continue",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureItem(IconData icon, String text, ThemeData theme) {
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 18, color: cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.5,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
