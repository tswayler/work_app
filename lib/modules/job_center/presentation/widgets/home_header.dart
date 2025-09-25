import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:badges/badges.dart' as badges;

import 'package:work_app/modules/job_center/presentation/widgets/job_center_leave_or_logout_sheet.dart';
import '../../auth/auth_state_notifier.dart';
import '../../providers/notification_provider.dart';
import '../../providers/jc_support_provider.dart'; // ✅ support provider

class JobCenterHeader extends ConsumerWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  const JobCenterHeader({super.key, required this.scaffoldKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final btnBg = isDark
        ? Colors.white.withOpacity(0.10)
        : Colors.black.withOpacity(0.08);

    // ✅ App notifications
    final notifications = ref.watch(notificationProvider);
    final unreadApp = notifications.where((n) => !n.isRead).length;

    // ✅ Support unread
    final unreadSupport = ref.watch(jcUnreadCountProvider);

    // ✅ Combined count
    final unreadCount = unreadApp + unreadSupport;

    // ✅ Display string (max "9+")
    final badgeText = unreadCount > 9 ? '9+' : '$unreadCount';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ⬅️ Leave/Logout
          InkWell(
            borderRadius: BorderRadius.circular(100),
            onTap: () {
              LeaveOrLogoutSheet.show(
                context,
                onLeave: () => context.go('/modules'),
                onLogout: () async {
                  await ref.read(authStateProvider.notifier).logOut();
                  if (context.mounted) context.go('/modules');
                },
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: btnBg,
              ),
              child: const Icon(
                LucideIcons.betweenHorizontalEnd,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),

          // 🖼️ Center logo
          Expanded(
            child: Center(
              child: Image.asset(
                'assets/images/logo_job_centre3.png',
                height: 46,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // 🔔 Notifications + Support combined with Badge
          InkWell(
            borderRadius: BorderRadius.circular(100),
            onTap: () => context.push('/jc/notifications'),
            child: Container(
              padding: const EdgeInsets.all(12),
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: btnBg,
              ),
              child: badges.Badge(
                showBadge: unreadCount > 0,
                badgeContent: Text(
                  badgeText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                badgeStyle: badges.BadgeStyle(
                  badgeColor: Colors.redAccent,
                  padding: const EdgeInsets.all(5),
                  elevation: 3,
                ),
                position: badges.BadgePosition.topEnd(top: -9, end: -4),
                child: const Icon(
                  LucideIcons.bell,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
