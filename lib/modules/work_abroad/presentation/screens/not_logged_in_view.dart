// lib/modules/work_abroad/presentation/widgets/not_logged_in_view.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotLoggedInView extends StatelessWidget {
  const NotLoggedInView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 64, color: cs.primary),
              const SizedBox(height: 12),
              Text(
                'You are not logged in.',
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Sign in to upload your documents and manage applications.',
                style: tt.bodyMedium?.copyWith(color: cs.onSurface.withOpacity(.7)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.login),
                label: const Text('Go to Login'),
                onPressed: () => context.go('/work-abroad/login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
