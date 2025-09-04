import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../providers/applied_jobs_provider.dart';
import '../widgets/applied_job_card.dart';

class WorkAbroadApplicationsScreen extends ConsumerWidget {
  const WorkAbroadApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appliedJobsAsync = ref.watch(appliedJobsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Applications'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 2,
      ),
      body: appliedJobsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) => const AppliedJobCard(
            isLoading: true,
            jobTitle: '',
            companyName: '',
            location: '',
            status: 'pending',
            appliedDate: null,
            onTap: _noop,
          ),
        ),
        error: (err, _) => _ErrorState(
          message: 'Failed to load applications:\n$err',
          onRetry: () {
            ref.invalidate(appliedJobsProvider);
            ref.read(appliedJobsProvider.notifier).fetchAppliedJobs();
          },
        ),
        data: (applications) {
          if (applications.isEmpty) {
            return _buildEmptyState(
              theme,
              onBrowseJobs: () => context.go('/work-abroad/jobs'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(appliedJobsProvider);
              await ref.read(appliedJobsProvider.notifier).fetchAppliedJobs();
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
              itemCount: applications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final app = applications[index];

                final jobTitle = app.jobTitle;
                final company = app.companyName;
                final location = app.location;
                final status = app.status ?? 'pending';

                return AppliedJobCard(
                  jobTitle: jobTitle,
                  companyName: company,
                  location: location,
                  status: status,
                  appliedDate: app.appliedAt,
                  isPendingWithdrawal: app.isWithdrawalPending, // ⏳ grey + disable
                  onTap: () {
                    context.push('/work-abroad/application-details', extra: app);
                  },
                  onWithdraw: () async {
                    final notifier = ref.read(appliedJobsProvider.notifier);
                    await notifier.requestWithdrawalWithGracePeriod(app.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          'Withdrawal scheduled. Finalizes in 2 minutes.',
                        ),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () => notifier.undoPendingWithdrawal(app.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Modern Empty State with Lottie animation
  Widget _buildEmptyState(ThemeData theme, {required VoidCallback onBrowseJobs}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('assets/animations/empty.json', height: 180),
            const SizedBox(height: 18),
            Text(
              "No applications yet",
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "When you apply for jobs, they will appear here for tracking.",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.black54,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onBrowseJobs,
              icon: const Icon(Icons.work_outline),
              label: const Text('Browse Jobs'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset('assets/animations/error.json', height: 160, repeat: false),
            const SizedBox(height: 12),
            Text(
              message,
              style: const TextStyle(fontSize: 16, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

void _noop() {}
