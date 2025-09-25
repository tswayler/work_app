// lib/modules/work_abroad/presentation/screens/saved_jobs_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../providers/work_abroad_saved_jobs_provider.dart';
import '../widgets/saved_job_card.dart';
import '../../theme/work_abroad_theme.dart'; // 👈 import your theme

class SavedJobsScreen extends ConsumerWidget {
  const SavedJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedJobs = ref.watch(savedJobsProvider);

    // 👇 Grab system brightness
    final brightness = Theme.of(context).brightness;

    // 👇 Pick the right theme and preserve brightness
    final themedata = brightness == Brightness.dark
        ? WorkAbroadTheme.darkTheme.copyWith(brightness: Brightness.dark)
        : WorkAbroadTheme.lightTheme.copyWith(brightness: Brightness.light);

    return Theme(
      data: themedata,
      child: Builder(
        builder: (context) {
          final cs = Theme.of(context).colorScheme;
          final tt = Theme.of(context).textTheme;

          return Scaffold(
            appBar: AppBar(
              title: const Text('Saved Jobs'),
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
            ),
            body: savedJobs.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.bookmark,
                      size: 72, color: cs.outline),
                  const SizedBox(height: 12),
                  Text(
                    'No saved jobs yet',
                    style: tt.titleMedium?.copyWith(color: cs.outline),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Save interesting opportunities to view them later',
                    style: tt.bodyMedium
                        ?.copyWith(color: cs.outlineVariant),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: savedJobs.length,
              separatorBuilder: (_, __) =>
              const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final job = savedJobs[index];
                return SavedJobCard(job: job);
              },
            ),
          );
        },
      ),
    );
  }
}
