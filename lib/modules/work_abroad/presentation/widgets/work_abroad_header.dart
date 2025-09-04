import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:work_app/modules/work_abroad/presentation/widgets/work_abroad_leave_or_logout_sweet_sheet.dart';

import '../../providers/auth_provider.dart';
import '../screens/work_abroad_notifications_screen.dart';


class WorkAbroadHeader extends ConsumerWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const WorkAbroadHeader({super.key, required this.scaffoldKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onSurface = Theme.of(context).colorScheme.onPrimary;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 🔁 Dashboard toggle (now uses SweetSheet)
                IconBtn(
                  icon: LucideIcons.betweenHorizontalEnd,
                  press: () {
                    LeaveOrLogoutSheet.show(
                      context,
                      onLeave: () => context.go('/modules'),
                      onLogout: () async {
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) context.go('/modules');
                      },
                    );
                  },
                ),

                // 🖼️ Centered logo
                Expanded(
                  child: Center(
                    child: Image.asset(
                      'assets/images/work_abroad1.png',
                      height: 46.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                // 🔔 Notification button
                IconBtn(
                  icon: LucideIcons.bell,
                  press: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) =>
                        const WorkAbroadNotificationsScreen(),
                        transitionsBuilder: (_, animation, __, child) {
                          const begin = Offset(1.0, 0.0);
                          const end = Offset.zero;
                          final tween = Tween(begin: begin, end: end)
                              .chain(CurveTween(curve: Curves.easeInOut));
                          return SlideTransition(position: animation.drive(tween), child: child);
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class IconBtn extends StatelessWidget {
  final IconData icon;
  final GestureTapCallback press;

  const IconBtn({
    super.key,
    required this.icon,
    required this.press,
  });

  @override
  Widget build(BuildContext context) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return InkWell(
      borderRadius: BorderRadius.circular(100.r),
      onTap: press,
      child: Container(
        padding: EdgeInsets.all(12.r),
        height: 46.r,
        width: 46.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.10), // chip background
        ),
        child: Icon(icon, color: onPrimary, size: 20.sp), // keep icons bright
      ),
    );
  }
}
