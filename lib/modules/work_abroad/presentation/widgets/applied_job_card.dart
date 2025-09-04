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

  /// ⏳ When true, the card is dimmed & disabled during the grace window.
  final bool isPendingWithdrawal;

  /// Optional note shown when `isPendingWithdrawal` is true.
  final String? pendingLabel;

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
  });

  /// ✅ Formats the applied date into a friendly string (Today, Yesterday, X days ago)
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final DateTime applied = appliedDate ?? DateTime.now();
    final bool disabled = isLoading || isPendingWithdrawal;
    final String withdrawingText = pendingLabel ?? 'Withdrawing… (2 min grace)';

    final pillColor = _statusColor(context, status);

    final content = Padding(
      padding: const EdgeInsets.all(16),
      child: isLoading
          ? _buildShimmer(theme)
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔹 JOB TITLE
          Text(
            jobTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: cs.primary,
            ),
          ),
          const SizedBox(height: 6),

          /// 🔹 COMPANY
          Text(
            companyName,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurface,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),

          /// 🔹 LOCATION + DATE
          Row(
            children: [
              Expanded(
                child: Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurface.withOpacity(0.7),
                  ),
                ),
              ),
              Text(
                'Applied: ${getRelativeDate(applied)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurface.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          /// 🔹 OUTLINED STATUS PILL
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.transparent,
                border: Border.all(color: pillColor, width: 1.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: pillColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),

          /// ⏳ Pending-withdraw note
          if (isPendingWithdrawal) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.timer_outlined,
                    size: 16, color: cs.onSurface.withOpacity(0.7)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    withdrawingText,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withOpacity(0.7),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),

          /// 🔹 ACTION BUTTONS
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onWithdraw != null)
                OutlinedButton(
                  onPressed: disabled ? null : onWithdraw,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: cs.error, width: 1.4),
                    foregroundColor: cs.error,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Withdraw'),
                ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: disabled ? null : onTap,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: cs.primary, width: 1.4),
                  foregroundColor: cs.primary,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('View'),
              ),
            ],
          ),
        ],
      ),
    );

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isPendingWithdrawal ? 0.5 : 1.0, // dim while pending
      child: IgnorePointer(
        ignoring: disabled, // disable interactions while loading or pending
        child: Card(
          margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          elevation: 0,
          color: cs.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: cs.outlineVariant,
              width: 1,
            ),
          ),
          child: content,
        ),
      ),
    );
  }

  Widget _buildShimmer(ThemeData theme) {
    final cs = theme.colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    final baseColor = isDark
        ? cs.surfaceVariant.withOpacity(0.25)
        : cs.surfaceVariant.withOpacity(0.6);
    final highlightColor = isDark
        ? cs.surface.withOpacity(0.25)
        : cs.surface.withOpacity(0.85);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 20, width: 200, color: cs.surface),
          const SizedBox(height: 10),
          Container(height: 16, width: 140, color: cs.surface),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Container(height: 14, color: cs.surface)),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 24,
            width: 100,
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 36,
                width: 100,
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                height: 36,
                width: 80,
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// ✅ Status Color mapped to scheme (works in light & dark)
  static Color _statusColor(BuildContext context, String status) {
    final cs = Theme.of(context).colorScheme;
    switch (status.toLowerCase()) {
      case 'under review':
      case 'pending':
      // a complementary accent (often orange/teal depending on seed)
        return cs.tertiary;
      case 'shortlisted':
        return cs.primary;
      case 'rejected':
        return cs.error;
      case 'hired':
      // success → use secondary (cyan in WA brand); stays readable in both modes
        return cs.secondary;
      default:
        return cs.onSurface.withOpacity(0.6);
    }
  }
}
