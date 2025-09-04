import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'payment_history_screen.dart';
import 'issue_report_screen.dart';
import 'faqs_screen.dart';
import 'privacy_policy_screen.dart';
import 'timesheet_history_screen.dart';

class BMUProfileScreen extends StatelessWidget {
  const BMUProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    const String? profileImage = null;
    const String fullName = 'Jermaine Laryea';
    const String yeaId = 'YEA123456';
    const String phoneNumber = '0552761907';

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: 35,
            child: Stack(
              children: [
                Container(color: colorScheme.primary),
                Positioned.fill(
                  child: Image.asset(
                    'assets/fullcard_bg1.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),
                Positioned(
                  top: 50,
                  right: 20,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(LucideIcons.x, size: 36, color: colorScheme.secondary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          profileImage != null
                              ? ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.asset(
                              profileImage,
                              width: 150,
                              height: 150,
                              fit: BoxFit.cover,
                            ),
                          )
                              : Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                _getInitials(fullName),
                                style: textTheme.headlineMedium?.copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 19),
                          Expanded(
                            child: Text(
                              fullName,
                              style: textTheme.headlineMedium?.copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(child: _buildBadge('YEA ID: $yeaId')),
                          const SizedBox(width: 8),
                          Expanded(child: _buildBadge('MOMO: $phoneNumber')),
                        ],
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 65,
            child: Container(
              color: colorScheme.surface,
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildProfileOptionCard(
                      context,
                      icon: LucideIcons.user,
                      label: 'My Details',
                      subLabel: 'View your personal information',
                      onTap: () => _showMyDetailsModal(context),
                    ),
                    const SizedBox(height: 6),
                    _buildProfileOptionCard(
                      context,
                      icon: LucideIcons.creditCard,
                      label: 'Payment History',
                      subLabel: 'View your payment history',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PaymentHistoryScreen()),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildProfileOptionCard(
                      context,
                      icon: LucideIcons.history,
                      label: 'Timesheet History',
                      subLabel: 'View your timesheet history',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TimesheetHistoryScreen()),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildProfileOptionCard(
                      context,
                      icon: LucideIcons.alertTriangle,
                      label: 'Report an Issue',
                      subLabel: 'Get support for your issues',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const IssueReportScreen()),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildProfileOptionCard(
                      context,
                      icon: LucideIcons.helpCircle,
                      label: 'FAQs',
                      subLabel: 'Frequently asked questions',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const FAQsScreen()),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildProfileOptionCard(
                      context,
                      icon: LucideIcons.fileText,
                      label: 'Privacy Policy',
                      subLabel: 'Read our privacy policy',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildProfileOptionCard(
                      context,
                      icon: LucideIcons.info,
                      label: 'App Version',
                      subLabel: 'Version 1.0.0',
                      onTap: () => _showAppVersionDialog(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white),
        ),
      ),
    );
  }

  void _showMyDetailsModal(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Wrap(
          children: [
            GFCard(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              title: GFListTile(
                title: Center(
                  child: Container(
                    height: 5,
                    width: 50,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                subTitle: const SizedBox(height: 10),
              ),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailTile(context, 'Module', 'Youth Employment Program', LucideIcons.briefcase),
                  _buildDetailTile(context, 'Region', '7', LucideIcons.mapPin),
                  _buildDetailTile(context, 'District', '250', LucideIcons.building),
                  _buildDetailTile(context, 'Registration ID', 'REG123456', LucideIcons.badge),
                  _buildDetailTile(context, 'Exit Date', '31 Dec 2024', LucideIcons.calendar),
                  const SizedBox(height: 20),
                  Center(
                    child: GFButton(
                      onPressed: () => Navigator.pop(context),
                      text: 'Close',
                      color: colorScheme.primary,
                      shape: GFButtonShape.pills,
                      textStyle: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile(
      BuildContext context,
      String label,
      String value,
      IconData icon,
      ) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return GFListTile(
      avatar: Icon(icon, color: colorScheme.primary),
      title: Text(label, style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
      subTitle: Text(value, style: textTheme.bodyMedium),
    );
  }

  void _showAppVersionDialog(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('App Version', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Current version: 1.0.0'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK', style: TextStyle(color: colorScheme.primary)),
          ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    return name.split(' ').map((e) => e[0]).take(2).join().toUpperCase();
  }

  Widget _buildProfileOptionCard(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String subLabel,
        required VoidCallback onTap,
      }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colorScheme.secondary.withOpacity(0.4),
              child: Icon(icon, color: colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(subLabel, style: textTheme.bodyMedium),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, color: Colors.black38),
          ],
        ),
      ),
    );
  }
}
