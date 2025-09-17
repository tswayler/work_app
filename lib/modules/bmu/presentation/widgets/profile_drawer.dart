// lib/modules/bmu/presentation/widgets/profile_drawer.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:go_router/go_router.dart';

import '../../providers/bmu_auth_provider.dart';
import '../../providers/bmu_profile_provider.dart';

class ProfileDrawer extends ConsumerWidget {
  final VoidCallback onCloseDrawer;

  const ProfileDrawer({super.key, required this.onCloseDrawer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final profile = ref.watch(bmuProfileProvider);

    if (profile == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            "No profile found.\nPlease log in.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.75, // 75% width
      child: SafeArea(
        child: Column(
          children: [
            // 🔹 Drawer Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(0.1),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: profile.profileImage.isNotEmpty
                        ? Colors.transparent
                        : cs.primary.withOpacity(0.15),
                    backgroundImage: profile.profileImage.isNotEmpty
                        ? NetworkImage(profile.profileImage)
                        : null,
                    child: profile.profileImage.isEmpty
                        ? Text(
                      _initialsFrom(profile.name),
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: cs.primary,
                      ),
                    )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    profile.name,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // 🔹 ID + Phone row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Chip(
                        icon: LucideIcons.badgeCheck,
                        text: profile.yeaId,
                        cs: cs,
                      ),
                      const SizedBox(width: 8),
                      _Chip(
                        icon: LucideIcons.phone,
                        text: profile.phone,
                        cs: cs,
                      ),
                    ],
                  )
                ],
              ),
            ),

            // 🔹 Navigation List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _DrawerTile(
                    icon: LucideIcons.creditCard,
                    label: 'Payment History',
                    onTap: () => context.push('/bmu/payment-history'),
                  ),
                  _DrawerTile(
                    icon: LucideIcons.history,
                    label: 'Timesheet History',
                    onTap: () => context.push('/bmu/timesheet-history'),
                  ),
                  const Divider(),
                  _DrawerTile(
                    icon: LucideIcons.alertTriangle,
                    label: 'Report an Issue',
                    onTap: () => context.push('/bmu/issue-report'),
                  ),
                  _DrawerTile(
                    icon: LucideIcons.helpCircle,
                    label: 'FAQs',
                    onTap: () => context.push('/bmu/faqs'),
                  ),
                  const Divider(),
                  _DrawerTile(
                    icon: LucideIcons.fileText,
                    label: 'Privacy Policy',
                    onTap: () => context.push('/bmu/privacy-policy'),
                  ),
                  _DrawerTile(
                    icon: LucideIcons.info,
                    label: 'App Version',
                    trailing: Text("1.0.0",
                        style: GoogleFonts.inter(
                            fontSize: 12, color: cs.onSurfaceVariant)),
                    onTap: () => _showAppVersionDialog(context),
                  ),
                ],
              ),
            ),

            // 🔹 Logout Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.red.shade400, width: 1.5),
                    foregroundColor: Colors.red.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: () async {
                    await ref.read(bmuAuthProvider.notifier).logout();
                    context.go('/bmu/login');
                  },
                  icon: const Icon(LucideIcons.logOut, size: 18),
                  label: Text(
                    'Logout',
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------- Drawer Tile ----------------
class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: cs.primary),
      title: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
        ),
      ),
      trailing: trailing ?? Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
      onTap: onTap,
    );
  }
}

/// ---------------- Chips ----------------
class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;
  final ColorScheme cs;

  const _Chip({required this.icon, required this.text, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(color: cs.outlineVariant.withOpacity(0.6)),
        ),
        color: cs.surfaceContainerHighest.withOpacity(0.4),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: cs.primary),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------- Utils ----------------
String _initialsFrom(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

void _showAppVersionDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('App Version'),
      content: const Text('Current version: 1.0.0'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('OK')),
      ],
    ),
  );
}
