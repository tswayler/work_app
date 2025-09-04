import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'issue_chat_screen.dart';

class IssueReportScreen extends StatelessWidget {
  const IssueReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5E6),
      body: SafeArea(
        child: Column(
          children: [
            // Top Third - Greeting
            Expanded(
              child: Container(
                color: const Color(0xFFFDF5E6),
                child: Center(
                  child: Text(
                    "Hi, I’m Big Benny!",
                    style: GoogleFonts.pacifico(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFEF3340),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .scale(delay: 200.ms, duration: 300.ms),
                ),
              ),
            ),

            // Middle Third - Bot Image
            Expanded(
              child: Container(
                color: const Color(0xFFFDF5E6),
                child: Center(
                  child: Image.asset(
                    'assets/bot.jpg',
                    width: 250,
                    height: 250,
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .moveY(begin: -30, end: 0, duration: 600.ms),
                ),
              ),
            ),

            // Bottom Third - Button
            Expanded(
              child: Container(
                color: const Color(0xFFFDF5E6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "How can I help you?",
                      style: GoogleFonts.roboto(
                        fontSize: 22,
                        color: Colors.black87,
                      ),
                    ).animate().fadeIn(delay: 500.ms),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _showIssuesModal(context),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: const Color(0xFFEF3340),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            "Start a new chat",
                            style: GoogleFonts.roboto(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showIssuesModal(BuildContext context) {
    final List<String> commonIssues = [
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

    showMaterialModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: const Color(0xFFFDF5E6),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close Button
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.black45),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),

            // Title
            Text(
              "Select an Issue",
              style: GoogleFonts.roboto(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            // List of Issues
            Expanded(
              child: ListView.builder(
                itemCount: commonIssues.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFFEF3340),
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                      ),
                      child: ListTile(
                        title: Text(
                          commonIssues[index],
                          style: GoogleFonts.roboto(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: Color(0xFFEF3340)),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => IssueChatScreen(
                                issue: commonIssues[index],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
