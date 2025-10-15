// lib/modules/work_abroad/presentation/widgets/applied_job_card.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class AppliedJobCard extends StatelessWidget {
  final String jobTitle;
  final String companyName;
  final String location;
  final String status;
  final DateTime? appliedDate;

  final VoidCallback onTap;
  final VoidCallback? onWithdraw;

  final bool isLoading;

  /// If true, the card shows a pending-withdrawal note and disables Withdraw.
  final bool isPendingWithdrawal;

  /// Optional custom label for the pending-withdrawal row.
  final String? pendingLabel;

  /// When provided and in the future, we’ll render “Withdrawal pending — X left”.
  final DateTime? withdrawPendingUntil;

  const AppliedJobCard({
    super.key,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.status,
    required this.onTap,
    this.onWithdraw,
    this.appliedDate,
    this.isLoading = false,
    this.isPendingWithdrawal = false,
    this.pendingLabel,
    this.withdrawPendingUntil,
  });

  /// Format relative time for the applied date.
  String _relativeApplied(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays <= 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final w = (diff.inDays / 7).floor();
    return '$w ${w == 1 ? 'week' : 'weeks'} ago';
  }

  /// Format time remaining for withdraw grace period.
  String? _timeLeftUntil(DateTime? until) {
    if (until == null) return null;
    final now = DateTime.now();
    if (!until.isAfter(now)) return null;
    final diff = until.difference(now);
    if (diff.inMinutes >= 1) {
      final m = diff.inMinutes;
      final s = diff.inSeconds % 60;
      return '$m min${m == 1 ? '' : 's'} ${s}s left';
    }
    return '${diff.inSeconds}s left';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final applied = appliedDate ?? DateTime.now();
    final pillColors = _statusColors(context, status);

    // Safe text
    final safeTitle = (jobTitle).trim().isEmpty ? 'Unknown Job' : jobTitle.trim();
    final safeCompany = (companyName).trim().isEmpty ? 'Unknown Company' : companyName.trim();
    final safeLocation = (location).trim().isEmpty ? 'N/A' : location.trim();

    // Pending withdrawal label (auto or custom)
    final autoLeft = _timeLeftUntil(withdrawPendingUntil);
    final pendingText = pendingLabel ??
        (autoLeft != null ? 'Withdrawal pending — $autoLeft' : 'Withdrawal pending');

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: isLoading
            ? _buildShimmer(cs)
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with avatar + title + company
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: cs.surfaceContainerHighest,
                    child: Icon(Icons.work_outline, color: cs.primary, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          safeTitle,
                          style: tt.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          safeCompany,
                          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Applied ${_relativeApplied(applied)}',
                          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Meta chips row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaChip(icon: Icons.place_outlined, label: safeLocation),
                  _MetaChip(
                    icon: Icons.label_important_outline,
                    label: status,
                    bg: pillColors.bg,
                    fg: pillColors.fg,
                  ),
                ],
              ),
            ),

            // Pending withdrawal note
            if (isPendingWithdrawal && (pendingText.isNotEmpty))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.timer_outlined, size: 16, color: cs.secondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        pendingText,
                        style: tt.bodySmall?.copyWith(
                          color: cs.secondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Footer with frosted glass effect
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  color: cs.surface.withOpacity(0.85),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (onWithdraw != null)
                        TextButton(
                          onPressed: isPendingWithdrawal ? null : onWithdraw,
                          style: TextButton.styleFrom(foregroundColor: cs.error),
                          child: const Text("Withdraw"),
                        ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Text(
                          "View Details",
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer(ColorScheme cs) {
    return Shimmer.fromColors(
      baseColor: cs.outlineVariant.withOpacity(0.3),
      highlightColor: cs.outlineVariant.withOpacity(0.15),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(height: 20, width: 200, color: cs.surface),
            const SizedBox(height: 12),
            Container(height: 14, width: 120, color: cs.surface),
            const SizedBox(height: 20),
            Container(height: 100, width: double.infinity, color: cs.surface),
            const SizedBox(height: 20),
            Container(height: 40, width: 140, color: cs.surface),
          ],
        ),
      ),
    );
  }

  static _PillColors _statusColors(BuildContext context, String status) {
    final cs = Theme.of(context).colorScheme;
    switch (status.toLowerCase()) {
      case 'pending':
      case 'under review':
        return _PillColors(cs.tertiaryContainer, cs.onTertiaryContainer);
      case 'shortlisted':
        return _PillColors(cs.primaryContainer, cs.onPrimaryContainer);
      case 'rejected':
        return _PillColors(cs.errorContainer, cs.onErrorContainer);
      case 'hired':
        return _PillColors(cs.secondaryContainer, cs.onSecondaryContainer);
      default:
        return _PillColors(cs.surfaceContainerHighest, cs.onSurfaceVariant);
    }
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? bg;
  final Color? fg;

  const _MetaChip({
    required this.icon,
    required this.label,
    this.bg,
    this.fg,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(icon, size: 16, color: fg ?? cs.primary),
      label: Text(label, overflow: TextOverflow.ellipsis),
      backgroundColor: bg ?? cs.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: TextStyle(color: fg ?? cs.onSurface),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide(color: cs.outlineVariant.withOpacity(0.5)),
    );
  }
}

class _PillColors {
  final Color bg;
  final Color fg;
  const _PillColors(this.bg, this.fg);
}
