// lib/modules/bmu/presentation/widgets/issue_selection_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../models/bmu_support_session.dart';
import '../../providers/bmu_support_provider.dart';
import '../../providers/bmu_profile_provider.dart';
import '../../service/support_bot_service.dart';

class IssueSelectionSheet extends ConsumerWidget {
  const IssueSelectionSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commonIssues = [
      'Login Issues',
      'Payment Issues',
      'Account Locked',
      'Unable to Access Features',
      'Data Synchronization Error',
      'App Crashes',
      'Missing Notifications',
      'Slow Performance',
      'Other Issue',
    ];

    final profile = ref.watch(bmuProfileProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: const Color(0xFFFDF5E6),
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
                color: Colors.grey.withOpacity(0.4),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),

          // 🔹 Title
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              "Select an Issue",
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),

          const Divider(height: 1, thickness: 0.6),

          // 🔹 Issues List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: commonIssues.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final issueTitle = commonIssues[index];
                final issueId =
                issueTitle.toLowerCase().replaceAll(" ", "_");

                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Navigator.pop(context);

                      // ✅ Use profile if available
                      final userName = profile?.name ?? "Guest User";
                      final phoneNumber = profile?.phone ?? "Unknown";

                      // Create new session
                      final session = SupportSession(
                        id: DateTime.now()
                            .millisecondsSinceEpoch
                            .toString(),
                        issueId: issueId,
                        issueTitle: issueTitle,
                        userName: userName,
                        phoneNumber: phoneNumber,
                        messages: const [],
                        status: SupportStatus.active,
                      );

                      final notifier =
                      ref.read(supportSessionProvider.notifier);
                      notifier.startSession(session);

                      // Seed with bot intro + predefined options
                      final startMsgs = SupportBotService.startConversation(
                        session.issueId,
                        session.issueTitle,
                      );
                      for (final msg in startMsgs) {
                        notifier.addMessage(session.id, msg);
                      }

                      // Navigate into chat
                      context.push(
                        '/bmu/support/chat',
                        extra: {'sessionId': session.id},
                      );
                    },
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      title: Text(
                        issueTitle,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Color(0xFFEF3340),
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
