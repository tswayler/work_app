// lib/modules/job_center/presentation/screens/jc_issue_report_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import '../models/jc_support_session.dart';
import '../presentation/widgets/jc_issue_selection_sheet.dart';
import '../providers/jc_support_provider.dart';


class JCIssueReportScreen extends ConsumerWidget {
  const JCIssueReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final sessions = ref.watch(jcSupportSessionProvider);

    // Find active session
    final activeSession = sessions.isNotEmpty
        ? sessions.lastWhere(
          (s) => s.isActive,
      orElse: () => JCSupportSession(
        id: '',
        issueId: 'unknown',
        issueTitle: 'Unknown Issue',
        userName: '',
        phoneNumber: '',
        messages: const [],
        status: JCSupportStatus.solved,
      ),
    )
        : null;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: const Icon(Icons.close, size: 26),
            color: cs.onSurface,
            onPressed: () => Navigator.pop(context),
          ),
        ),
        centerTitle: true,
        title: Text(
          "Job Center Support",
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Greeting
              Text(
                "Hi, I’m Jobby 🤖",
                style: GoogleFonts.pacifico(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: cs.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Bot Illustration
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/job_center_bot.jpg',
                  height: 200,
                  width: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.work,
                    size: 120,
                    color: cs.primary,
                  ),
                ),
              ),

              const Spacer(),

              // Prompt
              Text(
                "How can I help you today?",
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurface.withOpacity(0.9),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 28),

              // Start Chat Button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _showIssuesModal(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    "Start a new chat",
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: cs.onPrimary,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Resume Button if session exists
              if (activeSession != null && activeSession.isActive)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      context.push(
                        '/jobcenter/support/chat',
                        extra: {'sessionId': activeSession.id},
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: cs.primary, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      "Resume Chat (${activeSession.issueTitle})",
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: cs.primary,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  void _showIssuesModal(BuildContext context) {
    showMaterialModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const JCIssueSelectionSheet(),
    );
  }
}
