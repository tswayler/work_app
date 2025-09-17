import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../theme/work_abroad_theme.dart'; // 👈 import your theme

class AppliedJobCard extends StatelessWidget {
  final String jobTitle;
  final String companyName;
  final String location;
  final String status;
  final DateTime? appliedDate;
  final VoidCallback onTap;
  final VoidCallback? onWithdraw;
  final bool isLoading;
  final bool isPendingWithdrawal;
  final String? pendingLabel;
  final String? logoUrl;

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
    this.logoUrl,
  });

  /// ✅ Formats the applied date
  String getRelativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${(diff.inDays / 7).floor()} weeks ago';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final extras = Theme.of(context).extension<WorkAbroadExtraColors>();
    final applied = appliedDate ?? DateTime.now();

    final pillColors = _statusColors(context, status);

    // 🔹 Choose gradient based on brightness
    final gradientColors = Theme.of(context).brightness == Brightness.dark
        ? [extras?.darkHeaderBlue ?? cs.surface, cs.surface]
        : [extras?.lightHeaderBlend ?? cs.surface, cs.surface];

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: isPendingWithdrawal ? 0.65 : 1.0,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        elevation: 2,
        shadowColor: cs.shadow.withOpacity(0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cs.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: isLoading
            ? _buildShimmer(cs)
            : InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Gradient header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: cs.primary.withOpacity(0.1),
                      backgroundImage:
                      logoUrl != null ? NetworkImage(logoUrl!) : null,
                      child: logoUrl == null
                          ? Icon(Icons.business, color: cs.primary)
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            jobTitle,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            companyName,
                            style: textTheme.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 🔹 Meta row
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 16, color: cs.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        location,
                        style: textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      "Applied: ${getRelativeDate(applied)}",
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // 🔹 Status pill (softened)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: pillColors.bg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: textTheme.labelMedium?.copyWith(
                      color: pillColors.fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              // 🔹 Pending withdrawal note
              if (isPendingWithdrawal) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(Icons.timer_outlined,
                          size: 16, color: cs.secondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          pendingLabel ?? 'Withdrawing… (2 min grace)',
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.secondary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // 🔹 Frosted glass footer actions
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    color: cs.surface.withOpacity(0.85),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (onWithdraw != null)
                          TextButton(
                            onPressed:
                            isPendingWithdrawal ? null : onWithdraw,
                            style: TextButton.styleFrom(
                              foregroundColor: cs.error,
                            ),
                            child: const Text("Withdraw"),
                          ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: onTap,
                          style: FilledButton.styleFrom(
                            backgroundColor: cs.primaryContainer,
                            foregroundColor: cs.onPrimaryContainer,
                          ),
                          child: const Text("View"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ✅ Shimmer skeleton while loading
  Widget _buildShimmer(ColorScheme cs) {
    return Shimmer.fromColors(
      baseColor: cs.surfaceContainerHighest,
      highlightColor: cs.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(height: 20, width: 160, color: cs.surface),
            const SizedBox(height: 10),
            Container(height: 14, width: 100, color: cs.surface),
            const SizedBox(height: 10),
            Container(height: 12, width: double.infinity, color: cs.surface),
            const SizedBox(height: 20),
            Container(height: 20, width: 90, color: cs.surface),
          ],
        ),
      ),
    );
  }

  /// ✅ Status → softened pill colors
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

/// Helper class for pill bg/fg color pairing
class _PillColors {
  final Color bg;
  final Color fg;
  const _PillColors(this.bg, this.fg);
}
