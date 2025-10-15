// lib/modules/work_abroad/presentation/screens/application_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/applied_job.dart';
import '../../providers/work_abroad_user_profile_provider.dart'; // waCurrentUserProvider
// import '../../providers/work_abroad_applications_provider.dart';
import '../widgets/work_abroad_ticket_card.dart';

class ApplicationDetailScreen extends ConsumerWidget {
  final AppliedJob application;

  const ApplicationDetailScreen({super.key, required this.application});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final userAsync = ref.watch(waCurrentUserProvider);

    // --------- safe accessors ----------
    String _s(String? v, {String fallback = 'N/A'}) =>
        (v == null || v.trim().isEmpty) ? fallback : v.trim();

    // Your `AppliedJob` in this project may have nullable fields. Be defensive.
    final title    = _s(application.jobTitle,    fallback: application.job?.name ?? application.job?.name ?? 'Unknown Job');
    final company  = _s(application.companyName, fallback: 'Unknown Company');
    final location = _s(application.location,    fallback: 'N/A');
    final status   = _s(application.status,      fallback: 'pending');

    // Some versions of AppliedJob may not expose appliedAt or it may be nullable.
    // Try these in order; last resort = null (we'll print "—").
    final DateTime? appliedAt = (() {
      try {
        // If your model has a DateTime? appliedAt:
        // ignore: unnecessary_cast
        final dynamic v = (application as dynamic).appliedAt;
        if (v is DateTime) return v;
      } catch (_) {}
      return null;
    })();

    final appliedDate = _yyyyMmDd(appliedAt);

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
          final first = _s(user?.firstName, fallback: '');
          final last  = _s(user?.lastName,  fallback: '');
          final fullName = (('$first $last').trim().isEmpty) ? 'N/A' : '$first $last';
          final email   = _s(user?.email);
          final regCode = _s(user?.registrationCode);

          // Responsive ticket height
          final screenH = MediaQuery.of(context).size.height;
          final clampedTicketHeight = (screenH * 0.68).clamp(460.0, 720.0);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WATicketCard(
                  height: clampedTicketHeight.toDouble(),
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
                              location,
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

                      // (Optional) If you later persist a summary in AppliedJob, render here.

                      const SizedBox(height: 36),

                      // Your Info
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

                // Withdraw disabled until your provider exposes it.
                Center(
                  child: OutlinedButton.icon(
                    icon: Icon(Icons.cancel, color: cs.error),
                    label: Text(
                      'Withdraw Application',
                      style: TextStyle(color: cs.error),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: cs.error, width: 1.5),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () async {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Withdrawal isn’t available yet. Please add a withdraw() method to the applications provider.',
                          ),
                        ),
                      );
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

  static String _yyyyMmDd(DateTime? dt) {
    if (dt == null) return '—';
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
        return cs.tertiary;
      case 'shortlisted':
        return cs.primary;
      case 'rejected':
        return cs.error;
      case 'hired':
        return cs.secondary;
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
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 420;
            final items = <Widget>[
              _infoTile(context, icon: Icons.email, label: 'Email', value: email),
              _infoTile(context, icon: Icons.badge, label: 'Registration Code', value: regCode),
            ];

            if (isWide) {
              return Row(
                children: [
                  Expanded(child: items[0]),
                  const SizedBox(width: 12),
                  Expanded(child: items[1]),
                ],
              );
            }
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
      style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary),
    ),
  );
}

String _initialsFromName(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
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
