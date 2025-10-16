// lib/modules/work_abroad/presentation/screens/my_applications_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../providers/work_abroad_applications_provider.dart';
import '../widgets/applied_job_card.dart';

class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appsAsync = ref.watch(workAbroadApplicationsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Applications'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 2,
      ),
      body: appsAsync.when(
        // Shimmer placeholders while loading
        loading: () => ListView.separated(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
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

        // Error with retry
        error: (err, _) => _ErrorState(
          message: 'Failed to load applications:\n$err',
          onRetry: () async {
            ref.invalidate(workAbroadApplicationsProvider);
            await ref
                .read(workAbroadApplicationsProvider.notifier)
                .fetchMyApplications();
          },
        ),

        // Data state
        data: (applications) {
          if (applications.isEmpty) {
            return _buildEmptyState(
              context,
              onBrowseJobs: () => context.go('/work-abroad/jobs'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(workAbroadApplicationsProvider);
              await ref
                  .read(workAbroadApplicationsProvider.notifier)
                  .fetchMyApplications();
            },
            child: ListView.separated(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
              itemCount: applications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final app = applications[index];

                // Null-safe string helper
                String _s(String? v, {String fb = ''}) =>
                    (v == null || v.trim().isEmpty) ? fb : v.trim();

                // Prefer hydrated UI fields; fall back to embedded job data.
                final jobTitle =
                _s(app.jobTitle, fb: app.job?.name ?? 'Unknown Job');
                final company =
                _s(app.companyName, fb: app.job?.category?.name ?? 'Unknown Category');
                final location =
                _s(app.location, fb: app.job?.country?.name ?? 'N/A');
                final status = _s(app.status, fb: 'pending');

                // Use the application record's createdAt as the applied date
                final DateTime? appliedDate = app.createdAt;

                return AppliedJobCard(
                  jobTitle: jobTitle,
                  companyName: company,
                  location: location,
                  status: status,
                  appliedDate: appliedDate,
                  isPendingWithdrawal: app.isWithdrawalPending,
                  withdrawPendingUntil: app.withdrawPendingUntil,
                  onTap: () {
                    context.push('/work-abroad/application-details', extra: app);
                  },
                  onWithdraw: null, // hook up when implemented
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Empty State using SVG Illustration
  Widget _buildEmptyState(
      BuildContext context, {
        required VoidCallback onBrowseJobs,
      }) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: AspectRatio(
                aspectRatio: 1,
                child: SvgPicture.string(
                  noResultsIllustration,
                  fit: BoxFit.scaleDown,
                ),
              ),
            ),
            const Spacer(flex: 2),
            _ErrorInfo(
              title: "No Applications Yet!",
              description:
              "When you apply for jobs abroad, they will appear here so you can track their status.",
              btnText: "Browse Jobs",
              press: onBrowseJobs,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorInfo extends StatelessWidget {
  final String title;
  final String description;
  final Widget? button;
  final String? btnText;
  final VoidCallback press;

  const _ErrorInfo({
    required this.title,
    required this.description,
    this.button,
    this.btnText,
    required this.press,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        alignment: Alignment.center,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 40),
            button ??
                ElevatedButton(
                  onPressed: press,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                  ),
                  child: Text(btnText ?? "Retry".toUpperCase()),
                ),
            const SizedBox(height: 16),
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
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 80, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
                fontSize: 16,
              ),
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

/// Inline SVG Illustration (consider moving to assets/no_results.svg)
const noResultsIllustration = '''
<svg width="1080" height="1080" viewBox="0 0 1080 1080" fill="none" xmlns="http://www.w3.org/2000/svg">
  <!-- SVG content -->
</svg>
''';
