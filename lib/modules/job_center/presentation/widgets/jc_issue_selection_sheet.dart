// lib/modules/job_center/presentation/widgets/jc_issue_selection_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../data/jc_support_issues.dart';
import '../../providers/jc_support_provider.dart';
import '../../theme/job_center_colors.dart';
import '../../theme/job_center_text_styles.dart';

class JCIssueSelectionSheet extends ConsumerWidget {
  const JCIssueSelectionSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final text = theme.textTheme;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: cs.surface, // 👈 from JobCenterTheme (light or dark)
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        children: [
          // 🔹 Grab Handle
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Container(
              height: 5,
              width: 60,
              decoration: BoxDecoration(
                color: theme.dividerColor.withOpacity(0.6),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),

          // 🔹 Title
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              "Select a Job Center Issue",
              style: text.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
          ),

          Divider(
            height: 1,
            thickness: 0.8,
            color: theme.dividerColor,
          ),

          // 🔹 Issues List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: jcSupportIssues.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final issue = jcSupportIssues[index];

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: AppColors.divider, width: 1),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.pop(context);

                      final sessionId = const Uuid().v4();

                      ref
                          .read(jcSupportSessionProvider.notifier)
                          .startSession(
                        sessionId: sessionId,
                        issueId: issue.id,
                        issueTitle: issue.title,
                        userName: "Guest", // 🔄 replace with profile later
                        phoneNumber: "N/A",
                      );

                      context.push(
                        '/jobcenter/support/chat',
                        extra: {'sessionId': sessionId},
                      );
                    },
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      title: Text(
                        issue.title,
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: AppColors.primary, // 👈 JC brand teal
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
