import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/applied_job.dart';
import '../../providers/work_abroad_user_profile_provider.dart'; // waCurrentUserProvider
import '../../providers/applied_jobs_provider.dart';
import '../widgets/work_abroad_ticket_card.dart';

class ApplicationDetailScreen extends ConsumerWidget {
  final AppliedJob application;

  const ApplicationDetailScreen({super.key, required this.application});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final userAsync = ref.watch(waCurrentUserProvider);

    // Prefer persisted fields; fall back to runtime `job` if available
    final persistedTitle = application.jobTitle;
    final persistedCompany = application.companyName;
    final persistedLocation = application.location;
    final status = application.status ?? 'pending';

    final job = application.job; // Optional, runtime-only
    final title = (persistedTitle.isNotEmpty ? persistedTitle : (job?.title ?? 'Unknown Job'));
    final company = (persistedCompany.isNotEmpty ? persistedCompany : (job?.companyName ?? 'Unknown Company'));

    final location = persistedLocation.isNotEmpty
        ? persistedLocation
        : [
      job?.country ?? '',
      if ((job?.region ?? '').isNotEmpty) job!.region!,
    ].where((s) => s.isNotEmpty).join(', ');

    final appliedDate = _yyyyMmDd(application.appliedAt);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text('Application Details'),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('❌ Failed to load user info: $err')),
        data: (user) {
          final first = (user?.firstName ?? '').trim();
          final last  = (user?.lastName  ?? '').trim();
          final fullName = (('$first $last').trim().isEmpty) ? 'N/A' : '$first $last';
          final email = user?.email ?? 'N/A';
          final regCode = user?.registrationCode ?? 'N/A';

          // Responsive ticket height
          final screenH = MediaQuery.of(context).size.height;
          final ticketHeight = screenH * 0.68;
          final clampedTicketHeight = ticketHeight.clamp(460.0, 720.0);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WATicketCard(
                  height: clampedTicketHeight,
                  watermarkAsset: 'assets/images/work_abroad1.png',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title + company
                      Center(
                        child: Column(
                          children: [
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: textTheme.titleLarge?.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: cs.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              company,
                              style: textTheme.titleSmall?.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _statusPill(context, status),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),
                      Divider(color: cs.outlineVariant, thickness: 1),
                      const SizedBox(height: 28),

                      // Location + applied date
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 18, color: cs.onSurfaceVariant),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              location.isEmpty ? 'N/A' : location,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14,
                                color: cs.onSurface.withOpacity(0.7),
                              ),
                            ),
                          ),
                          _chip(
                            context,
                            label: 'Applied: $appliedDate',
                            icon: Icons.calendar_today,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      Divider(color: cs.outlineVariant, thickness: 1),

                      // Job Summary (only if runtime `job` has it)
                      if ((job?.summary ?? '').isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Icon(Icons.description_outlined, size: 22, color: cs.primary),
                            const SizedBox(width: 8),
                            Text(
                              'Job Summary',
                              style: textTheme.titleMedium?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest.withOpacity(0.35),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          child: Text(
                            job!.summary!,
                            style: textTheme.bodyLarge?.copyWith(
                              fontSize: 15,
                              color: cs.onSurface,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],

                      // ⭐ Push the Your Info section further down
                      const SizedBox(height: 36),

                      // Your Info (centered title + improved card)
                      Center(
                        child: Text(
                          'Your Info',
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _userInfoCard(
                        context,
                        fullName: fullName,
                        email: email,
                        regCode: regCode,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Center(
                  child: OutlinedButton.icon(
                    icon: Icon(Icons.cancel, color: cs.error),
                    label: Text('Withdraw Application',
                        style: TextStyle(color: cs.error)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: cs.error, width: 1.5),
                      padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () async {
                      try {
                        await ref
                            .read(appliedJobsProvider.notifier)
                            .cancelApplication(application.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('✅ Application withdrawn successfully')),
                          );
                          Navigator.pop(context);
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('❌ Failed to withdraw: $e')),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- helpers ---

  static String _yyyyMmDd(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Widget _chip(BuildContext context, {required String label, required IconData icon}) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(30),
        color: cs.secondaryContainer.withOpacity(0.35),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: cs.onSecondaryContainer),
          const SizedBox(width: 4),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              fontSize: 12,
              color: cs.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(BuildContext context, String status) {
    final color = _statusColor(context, status);
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12.5,
        ),
      ),
    );
  }

  static Color _statusColor(BuildContext context, String s) {
    final cs = Theme.of(context).colorScheme;
    switch (s.toLowerCase()) {
      case 'under review':
      case 'pending':
        return cs.tertiary; // complementary accent
      case 'shortlisted':
        return cs.primary;
      case 'rejected':
        return cs.error;
      case 'hired':
        return cs.secondary; // success
      default:
        return cs.onSurface.withOpacity(0.6);
    }
  }
}

/// A nicer card for the "Your Info" section
Widget _userInfoCard(
    BuildContext context, {
      required String fullName,
      required String email,
      required String regCode,
    }) {
  final cs = Theme.of(context).colorScheme;
  final textTheme = Theme.of(context).textTheme;

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: cs.surfaceContainerHighest.withOpacity(0.35),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: cs.outlineVariant, width: 1),
    ),
    child: Column(
      children: [
        // Top row: avatar + name
        Row(
          children: [
            _avatarFromName(context, fullName),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                fullName,
                style: textTheme.titleSmall?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Info grid
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 420;
            final items = <Widget>[
              _infoTile(context, icon: Icons.email, label: 'Email', value: email),
              _infoTile(context, icon: Icons.badge, label: 'Registration Code', value: regCode),
            ];

            if (isWide) {
              // 2 columns on wider ticket
              return Row(
                children: [
                  Expanded(child: items[0]),
                  const SizedBox(width: 12),
                  Expanded(child: items[1]),
                ],
              );
            }
            // 1 column on narrow screens
            return Column(
              children: [
                items[0],
                const SizedBox(height: 10),
                items[1],
              ],
            );
          },
        ),
      ],
    ),
  );
}

Widget _avatarFromName(BuildContext context, String name) {
  final cs = Theme.of(context).colorScheme;
  final initials = _initialsFromName(name);
  return CircleAvatar(
    radius: 18,
    backgroundColor: cs.primary.withOpacity(0.12),
    child: Text(
      initials,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: cs.primary,
      ),
    ),
  );
}

String _initialsFromName(String name) {
  final parts =
  name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return 'U';
  if (parts.length == 1) return parts.first.characters.first.toUpperCase();
  return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
}

Widget _infoTile(
    BuildContext context, {
      required IconData icon,
      required String label,
      required String value,
    }) {
  final cs = Theme.of(context).colorScheme;
  final textTheme = Theme.of(context).textTheme;

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(
      color: cs.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: cs.outlineVariant),
    ),
    child: Row(
      children: [
        Icon(icon, size: 18, color: cs.onSurfaceVariant),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: textTheme.bodyMedium?.copyWith(color: cs.onSurface),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}
