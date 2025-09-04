// lib/modules/job_center/presentation/screens/loading_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_state_notifier.dart';

class LoadingScreen extends ConsumerStatefulWidget {
  final String message;
  final Duration minDisplay;
  final String? nextRoute; // e.g. '/job-center/home'

  const LoadingScreen({
    super.key,
    this.message = 'Please wait...',
    this.minDisplay = const Duration(milliseconds: 800),
    this.nextRoute,
  });

  @override
  ConsumerState<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends ConsumerState<LoadingScreen> {
  late final DateTime _startedAt;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    debugPrint('[LoadingScreen] initState');
  }

  Future<void> _maybeNavigate(AuthStatus status) async {
    if (!mounted || _navigated) return;
    if (status != AuthStatus.authenticated) return;

    final elapsed = DateTime.now().difference(_startedAt);
    final remaining = widget.minDisplay - elapsed;
    final wait = remaining > Duration.zero ? remaining : Duration.zero;

    debugPrint('[LoadingScreen] Auth OK. Waiting ${wait.inMilliseconds}ms before navigate');

    _navigated = true;
    await Future.delayed(wait);

    if (!mounted) return;
    final target = widget.nextRoute ?? '/jobcenter/dashboard/home';
    debugPrint('[LoadingScreen] GoRouter -> $target');
    context.go(target);
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(authStateProvider);
    debugPrint('[LoadingScreen] build, auth=$status');

    // Navigate after this frame if authenticated (safe: no ref.listen in initState)
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeNavigate(status));

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset('assets/loaders/loader_1.json', width: 200, height: 200),
              const SizedBox(height: 20),
              Text(widget.message, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}
