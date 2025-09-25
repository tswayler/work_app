import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

import '../../providers/bmu_support_provider.dart';
import '../widgets/issue_selection_sheet.dart';
import '../../models/bmu_support_session.dart';

class IssueReportScreen extends ConsumerWidget {
  const IssueReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final sessions = ref.watch(supportSessionProvider);

    final activeSession = sessions.isNotEmpty
        ? sessions.lastWhere(
          (s) => s.isActive,
      orElse: () => SupportSession(
        id: '',
        issueId: 'unknown',
        issueTitle: 'Unknown Issue',
        userName: '',
        phoneNumber: '',
        messages: const [],
        status: SupportStatus.solved,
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
          "Support",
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
                "Hi, I’m Big Benny 👋",
                style: GoogleFonts.pacifico(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: cs.primary,
                ),
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .scale(delay: 200.ms, duration: 300.ms),

              const SizedBox(height: 24),

              // Bot Illustration
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/bot.jpg',
                  height: 200,
                  width: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.android,
                    size: 120,
                    color: cs.primary,
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .moveY(begin: -20, end: 0, duration: 600.ms),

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
              ).animate().fadeIn(delay: 400.ms),

              const SizedBox(height: 28),

              // Start/Resume Chat
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (sessions.length > 1) {
                      _showSessionsModal(context, sessions, cs);
                    } else {
                      _showIssuesModal(context);
                    }
                  },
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

              if (activeSession != null && activeSession.isActive)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      context.push(
                        '/bmu/support/chat',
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
      builder: (context) => const IssueSelectionSheet(),
    );
  }

  void _showSessionsModal(
      BuildContext context,
      List<SupportSession> sessions,
      ColorScheme cs,
      ) {
    showMaterialModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Your Support Sessions",
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      )),
                  const SizedBox(height: 16),
                  ...sessions.map((s) {
                    return ListTile(
                      title: Text(s.issueTitle,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w500,
                            color: cs.onSurface,
                          )),
                      subtitle: Text(
                        "Status: ${s.status.name}",
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pop(context);
                        context.push(
                          '/bmu/support/chat',
                          extra: {'sessionId': s.id},
                        );
                      },
                    );
                  }),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.add_circle_outline),
                    title: Text("Start a new chat",
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          color: cs.primary,
                        )),
                    onTap: () {
                      Navigator.pop(context);
                      _showIssuesModal(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
