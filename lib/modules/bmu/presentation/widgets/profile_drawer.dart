import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:go_router/go_router.dart';

import '../../providers/bmu_auth_provider.dart';
import '../../providers/bmu_profile_provider.dart';

class _HeaderResponsive extends StatelessWidget {
  final ColorScheme cs;
  final bool isCompact;
  final bool isMedium;
  final bool isLarge;
  final String fullName;
  final String? profileImage;
  final String yeaId;
  final String momoNumber;

  const _HeaderResponsive({
    required this.cs,
    required this.isCompact,
    required this.isMedium,
    required this.isLarge,
    required this.fullName,
    required this.profileImage,
    required this.yeaId,
    required this.momoNumber,
  });

  @override
  Widget build(BuildContext context) {
    final double avatarOuter = isLarge ? 84 : (isMedium ? 72 : 64);
    final double titleSize = isLarge ? 22 : (isMedium ? 20 : 18);
    final double headerPadH = 16;
    final double headerPadV = isCompact ? 12 : 16;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: EdgeInsets.fromLTRB(headerPadH, headerPadV, headerPadH, headerPadV),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.primaryContainer.withOpacity(0.35),
            cs.surface,
          ],
        ),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.55), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: (isMedium || isLarge)
          ? Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _ProfileAvatar(
            size: avatarOuter,
            image: profileImage,
            initials: _initialsFrom(fullName),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AutoSizeText(
                  fullName,
                  style: GoogleFonts.inter(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _InfoChip(
                        icon: LucideIcons.badgeCheck,
                        label: 'ID',
                        value: yeaId,
                        cs: cs,
                        compact: true,
                        onCopy: () =>
                            _copy(context, yeaId, 'YEA ID copied'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _NetworkChip(
                        momoNumber: momoNumber,
                        cs: cs,
                        compact: true,
                        onCopy: () =>
                            _copy(context, momoNumber, 'MoMo copied'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _ProfileAvatar(
            size: avatarOuter,
            image: profileImage,
            initials: _initialsFrom(fullName),
          ),
          const SizedBox(height: 10),
          AutoSizeText(
            fullName,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: titleSize,
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
            maxLines: 1,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _InfoChip(
                  icon: LucideIcons.badgeCheck,
                  label: 'ID',
                  value: yeaId,
                  cs: cs,
                  compact: true,
                  onCopy: () =>
                      _copy(context, yeaId, 'YEA ID copied'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _NetworkChip(
                  momoNumber: momoNumber,
                  cs: cs,
                  compact: true,
                  onCopy: () =>
                      _copy(context, momoNumber, 'MoMo copied'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static void _copy(BuildContext context, String text, String toast) async {
    await Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(toast)));
  }
}



class ProfileDrawer extends ConsumerWidget {
  final VoidCallback onCloseDrawer;

  const ProfileDrawer({super.key, required this.onCloseDrawer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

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

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final isCompact = w < 360;
          final isMedium = w >= 360 && w < 600;
          final isLarge = w >= 600;

          return Column(
            children: [
              _HeaderResponsive(
                cs: cs,
                isCompact: isCompact,
                isMedium: isMedium,
                isLarge: isLarge,
                fullName: profile.name,
                profileImage: profile.profileImage.isNotEmpty ? profile.profileImage : null,
                yeaId: profile.yeaId,
                momoNumber: profile.phone,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16, isCompact ? 6 : 12, 16, 0),
                  children: [
                    _SectionLabel('History', cs: cs),
                    _DrawerTile(
                      icon: LucideIcons.creditCard,
                      label: 'Payment History',
                      dense: isCompact,
                      onTap: () => context.push('/bmu/payment-history'),
                    ),
                    _DrawerTile(
                      icon: LucideIcons.history,
                      label: 'Timesheet History',
                      dense: isCompact,
                      onTap: () => context.push('/bmu/timesheet-history'),
                    ),
                    SizedBox(height: isCompact ? 12 : 16),
                    _SectionLabel('Support', cs: cs),
                    _DrawerTile(
                      icon: LucideIcons.alertTriangle,
                      label: 'Report an Issue',
                      dense: isCompact,
                      onTap: () => context.push('/bmu/report-issue'),
                    ),
                    _DrawerTile(
                      icon: LucideIcons.helpCircle,
                      label: 'FAQs',
                      dense: isCompact,
                      onTap: () => context.push('/bmu/faqs'),
                    ),
                    SizedBox(height: isCompact ? 12 : 16),
                    _SectionLabel('Legal', cs: cs),
                    _DrawerTile(
                      icon: LucideIcons.fileText,
                      label: 'Privacy Policy',
                      dense: isCompact,
                      onTap: () => context.push('/bmu/privacy-policy'),
                    ),
                    _DrawerTile(
                      icon: LucideIcons.info,
                      label: 'App Version',
                      dense: isCompact,
                      trailing: _Pill(text: '1.0.0', cs: cs, compact: isCompact),
                      onTap: () => _showAppVersionDialog(context),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _LogoutButton(compact: isCompact),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// ---------------- Section Label ----------------
class _SectionLabel extends StatelessWidget {
  final String text;
  final ColorScheme cs;
  const _SectionLabel(this.text, {required this.cs});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
          color: cs.onSurface.withOpacity(0.6),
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
  final bool dense;

  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mutedIcon = cs.onSurface.withOpacity(0.65);
    final hPad = dense ? 10.0 : 12.0;
    final vPad = dense ? 10.0 : 12.0;
    final iconSize = dense ? 18.0 : 20.0;
    final tileRadius = 14.0;

    return Padding(
      padding: EdgeInsets.only(bottom: dense ? 8 : 10),
      child: Material(
        color: cs.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tileRadius),
          side: BorderSide(color: cs.outlineVariant.withOpacity(0.6), width: 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(tileRadius),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
            child: Row(
              children: [
                Container(
                  height: dense ? 36 : 40,
                  width: dense ? 36 : 40,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red, width: 1.2),
                    borderRadius: BorderRadius.circular(10),
                    color: cs.primaryContainer.withOpacity(0.18),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: mutedIcon, size: iconSize),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AutoSizeText(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: dense ? 15 : 16,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                    maxLines: 1,
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing!,
                ],
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, color: mutedIcon, size: dense ? 18 : 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------------- Pill Widget ----------------
class _Pill extends StatelessWidget {
  final String text;
  final ColorScheme cs;
  final bool compact;
  const _Pill({required this.text, required this.cs, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 4 : 6),
      decoration: ShapeDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.55),
        shape: StadiumBorder(
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.6)),
        ),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: compact ? 11.5 : 12,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
        ),
      ),
    );
  }
}

/// ---------------- Avatar Widget ----------------
class _ProfileAvatar extends StatelessWidget {
  final double size;
  final String? image;
  final String initials;

  const _ProfileAvatar({
    required this.size,
    required this.image,
    required this.initials,
  });

  @override
  Widget build(BuildContext context) {
    final radius = size / 2;

    return CircleAvatar(
      radius: radius,
      backgroundColor: image == null ? Colors.grey.shade300 : Colors.transparent,
      backgroundImage: image != null ? NetworkImage(image!) : null,
      child: image == null
          ? Text(
        initials,
        style: GoogleFonts.inter(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      )
          : null,
    );
  }
}

/// ---------------- Info Chip ----------------
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final ColorScheme cs;
  final VoidCallback onCopy;
  final bool compact;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.cs,
    required this.onCopy,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final mutedIcon = cs.onSurface.withOpacity(0.65);
    final padH = compact ? 8.0 : 10.0;
    final padV = compact ? 6.0 : 8.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
      decoration: ShapeDecoration(
        color: cs.surface,
        shape: StadiumBorder(side: BorderSide(color: cs.primary, width: 1.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 14 : 16, color: mutedIcon),
          const SizedBox(width: 6),
          Flexible(
            child: AutoSizeText(
              '$label: $value',
              maxLines: 1,
              minFontSize: 10,
              style: GoogleFonts.inter(
                fontSize: compact ? 12.5 : 13,
                fontWeight: FontWeight.w700,
                color: cs.primary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: onCopy,
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Icon(LucideIcons.copy, size: compact ? 14 : 16, color: mutedIcon),
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------- Network Chip ----------------
class _NetworkChip extends StatelessWidget {
  final String momoNumber;
  final ColorScheme cs;
  final VoidCallback onCopy;
  final bool compact;

  const _NetworkChip({
    required this.momoNumber,
    required this.cs,
    required this.onCopy,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final logoPath = _networkLogo(momoNumber);
    final mutedIcon = cs.onSurface.withOpacity(0.65);
    final padH = compact ? 8.0 : 10.0;
    final padV = compact ? 6.0 : 8.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
      decoration: ShapeDecoration(
        color: cs.surface,
        shape: StadiumBorder(side: BorderSide(color: cs.primary, width: 1.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(logoPath, width: compact ? 16 : 18, height: compact ? 16 : 18),
          const SizedBox(width: 6),
          Flexible(
            child: AutoSizeText(
              momoNumber,
              maxLines: 1,
              minFontSize: 10,
              style: GoogleFonts.inter(
                fontSize: compact ? 12.5 : 13,
                fontWeight: FontWeight.w700,
                color: cs.primary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: onCopy,
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Icon(LucideIcons.copy, size: compact ? 14 : 16, color: mutedIcon),
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------- Logout Button ----------------
class _LogoutButton extends ConsumerWidget {
  final bool compact;
  const _LogoutButton({this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    const lightRedOutline = Color(0xFFEF9A9A);
    final lightGreyBg = Theme.of(context).brightness == Brightness.dark
        ? cs.surfaceContainerHighest.withOpacity(0.25)
        : Colors.grey.shade100;
    final redText = Colors.red.shade700;

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: lightGreyBg,
        foregroundColor: redText,
        side: const BorderSide(color: lightRedOutline, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: EdgeInsets.symmetric(vertical: compact ? 10 : 12),
      ),
      onPressed: () async {
        await ref.read(bmuAuthProvider.notifier).logout(); // ← no args
        context.go('/bmu/login');
      },


      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.logOut, color: redText),
          const SizedBox(width: 8),
          Text(
            'Logout',
            style: GoogleFonts.inter(
              fontSize: compact ? 15 : 16,
              fontWeight: FontWeight.w800,
              color: redText,
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------- Utils ----------------
String _networkLogo(String momoNumber) {
  if (momoNumber.length < 3) return 'assets/default_logo.png';
  final prefix = momoNumber.substring(0, 3);
  if (['024', '054', '055', '059'].contains(prefix)) return 'assets/mtn.png';
  if (['026', '056'].contains(prefix)) return 'assets/attg.png';
  if (['020', '050'].contains(prefix)) return 'assets/telecel.png';
  return 'assets/default_logo.png';
}

String _initialsFrom(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
}

void _showAppVersionDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('App Version'),
      content: const Text('Current version: 1.0.0'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
      ],
    ),
  );
}
