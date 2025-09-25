import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:go_router/go_router.dart';
import 'package:badges/badges.dart' as badges;

import '../../pdf/shortlist_letter.dart';
import '../../providers/bmu_notification_provider.dart';
import '../../providers/bmu_support_provider.dart';
import '../widgets/profile_drawer.dart';
import '../widgets/timesheet_modal.dart';
import '../widgets/bmu_icon_button.dart';
import '../widgets/quick_action_card.dart';

// ⬇️ SweetSheet helper + BMU auth provider
import '../widgets/bmu_leave_or_logout_sheet.dart';
import '../../providers/bmu_auth_provider.dart';

class BMUHomeScreen extends ConsumerStatefulWidget {
  const BMUHomeScreen({super.key});

  @override
  ConsumerState<BMUHomeScreen> createState() => _BMUHomeScreenState();
}

class _BMUHomeScreenState extends ConsumerState<BMUHomeScreen> {
  final AdvancedDrawerController _advancedDrawerController =
  AdvancedDrawerController();

  // ✅ Reordered & cleaned list: Shortlist → Engagement → Timesheet
  final List<Map<String, dynamic>> _gridItems = const [
    {'icon': LucideIcons.checkCheck, 'text': 'Shortlist Letter'},
    {'icon': LucideIcons.mail, 'text': 'Engagement Letter'},
    {'icon': LucideIcons.clipboardList, 'text': 'Timesheet'},
  ];

  void _handleQuickActionTap(BuildContext context, String label) {
    switch (label) {
      case 'Shortlist Letter':
        context.push(
          '/bmu/shortlist-letter',
          extra: ShortlistLetterData(
            recipientName: 'ASHALLEY ADDO',
            verificationCode: '29133391040007',
            module: 'Community',
            region: 'Greater Accra',
            district: 'Weija Gbawe Municipal',
            momoNumber: '0240792133',
            surname: 'ADDO',
            firstName: 'ASHALLEY',
            date: DateTime.now(),
            logoAssetPath: 'assets/logo1.png',
            photoAssetPath: 'assets/images/corrporate.jpg',
            qrCodeAssetPath: 'assets/images/codebar.png',
          ),
        );
        break;

      case 'Engagement Letter':
        context.push('/bmu/engagement-letter');
        break;

      case 'Timesheet':
        showTimesheetModal(context);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // ✅ Watch unread notifications
    final notifications = ref.watch(bmuNotificationProvider);
    final unreadCount = notifications.where((n) => !n.isRead).length;

    // ✅ Watch active support sessions
    final supportSessions = ref.watch(supportSessionProvider);
    final hasActiveSupport = supportSessions.any((s) => s.isActive);

    // ✅ Combine badge counts
    final totalBadgeCount = unreadCount + (hasActiveSupport ? 1 : 0);

    return AdvancedDrawer(
      backdropColor: colorScheme.surface,
      controller: _advancedDrawerController,
      animationCurve: Curves.easeInOut,
      animationDuration: const Duration(milliseconds: 300),
      animateChildDecoration: true,
      rtlOpening: false,
      openScale: 0.85,
      openRatio: 0.85,
      childDecoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      drawer: ProfileDrawer(
        onCloseDrawer: () => _advancedDrawerController.hideDrawer(),
      ),
      child: Scaffold(
        body: Column(
          children: [
            // Header Section
            Expanded(
              flex: 4,
              child: Stack(
                children: [
                  Container(color: colorScheme.primary),
                  Positioned.fill(
                    child: Image.asset(
                      'assets/fullcard_bg1.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  Center(
                    child: Image.asset(
                      'assets/logo1.png',
                      width: 200,
                      height: 200,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Positioned(
                    top: 40,
                    left: 20,
                    child: Row(
                      children: [
                        // Open drawer
                        BMUIconButton(
                          icon: LucideIcons.galleryHorizontalEnd,
                          onPressed: () =>
                              _advancedDrawerController.showDrawer(),
                        ),
                        const SizedBox(width: 16),
                        // Modules (SweetSheet: Leave or Logout)
                        BMUIconButton(
                          icon: LucideIcons.betweenHorizontalEnd,
                          onPressed: () {
                            BMULeaveOrLogoutSheet.show(
                              context,
                              onLeave: () => context.go('/modules'),
                              onLogout: () async {
                                await ref
                                    .read(bmuAuthProvider.notifier)
                                    .logout();
                                if (mounted) context.go('/modules');
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 40,
                    right: 20,
                    child: badges.Badge(
                      position: badges.BadgePosition.topEnd(top: -8, end: -8),
                      showBadge: totalBadgeCount > 0,
                      badgeStyle: const badges.BadgeStyle( // ✅ make badge black
                        badgeColor: Colors.black54,
                        padding: EdgeInsets.all(6),
                      ),
                      badgeContent: Text(
                        totalBadgeCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      child: BMUIconButton(
                        icon: LucideIcons.bell,
                        onPressed: () => context.push('/bmu/notifications'),
                      ),
                    ),
                  ),

                ],
              ),
            ),

            // Quick Actions Section
            Expanded(
              flex: 6,
              child: Container(
                color: colorScheme.surface,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AutoSizeText(
                      'Quick Actions',
                      style: textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: List.generate(_gridItems.length, (index) {
                        final item = _gridItems[index];
                        return QuickActionCard(
                          icon: item['icon'] as IconData,
                          text: item['text'] as String,
                          onTap: () =>
                              _handleQuickActionTap(context, item['text'] as String),
                        );
                      }),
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
}
