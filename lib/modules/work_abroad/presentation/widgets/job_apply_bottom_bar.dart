// lib/modules/work_abroad/presentation/widgets/job_apply_bottom_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';

import '../../models/work_abroad_notifications.dart';
import '../../providers/work_abroad_applications_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/work_abroad_notifications_provider.dart';
import '../../providers/work_abroad_saved_jobs_provider.dart';
import 'show_job_apply_confirmation_dialog.dart';

class JobApplyBottomBar extends ConsumerStatefulWidget {
  final int jobId;
  final String jobTitle;
  final String companyName;
  final String location;
  final Color color;

  const JobApplyBottomBar({
    super.key,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.color,
  });

  @override
  ConsumerState<JobApplyBottomBar> createState() => _JobApplyBottomBarState();
}

class _JobApplyBottomBarState extends ConsumerState<JobApplyBottomBar> {
  bool _isApplying = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    final bool isLoggedIn = ref.watch(authProvider);
    final appsAsync = ref.watch(workAbroadApplicationsProvider);

    // saved jobs
    final bool isSaved = ref.watch(isJobSavedProvider(widget.jobId));
    final toggleSaved = ref.read(toggleSavedJobProvider(widget.jobId));

    // already applied?
    final bool hasApplied =
        appsAsync.asData?.value.any((a) => a.jobId == widget.jobId) ?? false;

    Future<void> _handleToggleSaved() async {
      if (_isApplying) return;
      await toggleSaved();
      if (!mounted) return;

      final nowSaved = ref.read(isJobSavedProvider(widget.jobId));
      _showToast(
        context: context,
        type: nowSaved ? ToastificationType.success : ToastificationType.info,
        title: nowSaved ? 'Saved to jobs' : 'Removed from saved jobs',
      );
    }

    Future<void> _handleApply() async {
      if (_isApplying) return;

      if (!isLoggedIn) {
        context.go('/work-abroad/login');
        return;
      }

      await showJobApplyConfirmationDialog(
        context: context,
        ref: ref,
        jobId: widget.jobId.toString(),
        jobTitle: widget.jobTitle,
        companyName: widget.companyName,
        location: widget.location,
        onConfirmed: () async {
          if (mounted) setState(() => _isApplying = true);
          try {
            final created = await ref
                .read(workAbroadApplicationsProvider.notifier)
                .applyToJob(jobId: widget.jobId);

            // in-app notification
            ref.read(workAbroadNotificationsProvider.notifier).addNotification(
              WorkAbroadNotification(
                title:
                created != null ? "Application Submitted" : "Application Sent",
                body:
                "You applied for ${widget.jobTitle} at ${widget.companyName}.",
                type: WorkAbroadNotificationType.jobApplication,
                metadata: {"jobId": widget.jobId},
              ),
            );

            if (!mounted) return;
            _showToast(
              context: context,
              type: ToastificationType.success,
              title: 'Application submitted',
              description: '${widget.jobTitle} • ${widget.companyName}',
            );
          } on ApplyException catch (e) {
            if (!mounted) return;
            final bullets = e.eligibilityErrors.isNotEmpty
                ? e.eligibilityErrors
                : _fallbackBulletsFromMessage(e.message);

            _showEligibilityToast(
              context: context,
              header: (e.statusCode == 400 || e.statusCode == 422)
                  ? 'Not eligible'
                  : 'Couldn’t apply',
              details: bullets.isNotEmpty ? bullets : [e.message],
              fullMessage: e.message,
            );
          } on StateError catch (e) {
            if (!mounted) return;
            final bullets = _fallbackBulletsFromMessage(e.message);
            _showEligibilityToast(
              context: context,
              header: 'Couldn’t apply',
              details: bullets.isNotEmpty ? bullets : [e.message],
              fullMessage: e.message,
            );
          } catch (e) {
            if (!mounted) return;
            _showEligibilityToast(
              context: context,
              header: 'Unexpected error',
              details: [e.toString()],
              fullMessage: e.toString(),
            );
          } finally {
            if (mounted) setState(() => _isApplying = false);
          }
        },
      );
    }

    final bool applyDisabled = hasApplied || _isApplying;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Save
            IconButton(
              tooltip: isSaved ? 'Unsave job' : 'Save job',
              icon: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_outline,
                color: isSaved ? cs.primary : cs.onSurfaceVariant,
              ),
              onPressed: _isApplying ? null : _handleToggleSaved,
            ),
            const SizedBox(width: 8),

            // Apply
            Expanded(
              child: ElevatedButton.icon(
                icon: _isApplying
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(LucideIcons.send),
                label: Text(
                  hasApplied
                      ? 'Already Applied'
                      : (_isApplying ? 'Applying…' : 'Apply'),
                  style: tt.labelLarge?.copyWith(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: applyDisabled ? Colors.grey : cs.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: applyDisabled ? null : _handleApply,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------
  // Toast helpers
  // ---------------------------

  void _showToast({
    required BuildContext context,
    required ToastificationType type,
    required String title,
    String? description,
  }) {
    toastification.show(
      context: context,
      type: type,
      style: ToastificationStyle.fillColored,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 3),
      showProgressBar: true,
      title: Text(title),
      description: description != null ? Text(description) : null,
    );
  }

  /// Rich toast for eligibility & validation errors.
  void _showEligibilityToast({
    required BuildContext context,
    required String header,
    required List<String> details,
    String? fullMessage,
  }) {
    final List<Widget> messageWidgets = [
      ...details.map((e) => Text('• $e')).toList(),
      if (fullMessage != null && fullMessage.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(
          fullMessage,
          style: const TextStyle(fontSize: 13, height: 1.3),
        ),
      ],
    ];

    toastification.show(
      context: context,
      type: ToastificationType.error,
      style: ToastificationStyle.fillColored,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 8),
      showProgressBar: true,
      title: Text(header),
      description: SizedBox(
        height: 160,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: messageWidgets,
          ),
        ),
      ),
    );
  }

  /// Break a single server message into bullet-ish lines.
  List<String> _fallbackBulletsFromMessage(String msg) {
    final parts = msg
        .split(RegExp(r'\. |\n|, and |;'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // Remove common preamble like "You are not eligible because..."
    return parts
        .where((p) => !p.toLowerCase().startsWith('you are not eligible'))
        .toList();
  }
}

/// If you didn’t import this earlier, add it to your provider file.
/// This is the structured exception your applications provider can throw.
class ApplyException implements Exception {
  final String message;
  final int? statusCode;
  final List<String> eligibilityErrors;
  ApplyException(this.message, {this.statusCode, this.eligibilityErrors = const []});

  @override
  String toString() => message;
}
