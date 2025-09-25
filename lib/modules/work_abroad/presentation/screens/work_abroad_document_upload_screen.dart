// lib/modules/work_abroad/presentation/screens/work_abroad_document_upload_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../providers/auth_provider.dart';
import '../../providers/work_abroad_user_profile_provider.dart';
import '../../theme/work_abroad_theme.dart';
import '../widgets/upload_document_cards.dart';
import '../widgets/profile_image_modal.dart';
import 'work_abroad_guest_profile_screen.dart';

class WorkAbroadDocumentUploadScreen extends ConsumerStatefulWidget {
  const WorkAbroadDocumentUploadScreen({super.key});

  @override
  ConsumerState<WorkAbroadDocumentUploadScreen> createState() =>
      _WorkAbroadDocumentUploadScreenState();
}

class _WorkAbroadDocumentUploadScreenState
    extends ConsumerState<WorkAbroadDocumentUploadScreen> {
  void _showErrorSnackbar(String message) {
    final cs = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: cs.errorContainer,
        behavior: SnackBarBehavior.floating,
        content: Row(
          children: [
            Icon(Icons.error_outline, color: cs.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: TextStyle(color: cs.onErrorContainer)),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ref.refresh(waCurrentUserProvider);
              },
              style: TextButton.styleFrom(foregroundColor: cs.onErrorContainer),
              child: const Text("Retry"),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'Close',
          textColor: cs.onErrorContainer,
          onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(waCurrentUserProvider);
    final cs = Theme.of(context).colorScheme;
    final extras = Theme.of(context).extension<WorkAbroadExtraColors>();
    final tt = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;

    final adaptiveColor =
    brightness == Brightness.light ? cs.primary : Colors.white;

    return Scaffold(
      body: userAsync.when(
        loading: () => _buildLoadingLayout(),
        error: (err, _) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showErrorSnackbar('Failed to load profile. Please try again.');
          });
          return _buildLoadingLayout();
        },
        data: (user) {
          if (user == null) {
            return const WorkAbroadGuestProfileScreen();
          }

          final fullName = '${user.firstName} ${user.lastName}'.trim();
          final email = user.email;
          final phone = user.phoneNumber ?? 'N/A';
          final regCode = user.registrationCode ?? 'No Code';

          return CustomScrollView(
            slivers: [
              /// HEADER
              SliverAppBar(
                expandedHeight: 320.h,
                pinned: true,
                backgroundColor: extras?.darkHeaderBlue ?? cs.primary,
                foregroundColor: cs.onPrimary,
                actions: [
                  IconButton(
                    icon: Icon(LucideIcons.logOut, color: cs.onPrimary),
                    tooltip: 'Log Out',
                    onPressed: () => _confirmLogout(context),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset('assets/wa_bg_2img.png', fit: BoxFit.cover),
                      Container(
                        color: brightness == Brightness.light
                            ? cs.primary.withOpacity(0.25)
                            : Colors.black.withOpacity(0.45),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: EdgeInsets.only(
                              bottom: 12.h, left: 16.w, right: 16.w),
                          child: Transform.translate(
                            offset: Offset(0, -20.h),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () =>
                                      showProfileImageModal(context, ref, user),
                                  child: Container(
                                    padding: EdgeInsets.all(3.w),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [cs.secondary, cs.primary],
                                      ),
                                    ),
                                    child: CircleAvatar(
                                      radius: 40.r,
                                      backgroundColor: Colors.white,
                                      backgroundImage: (user.profileImage !=
                                          null &&
                                          user.profileImage!.isNotEmpty)
                                          ? NetworkImage(user.profileImage!)
                                          : null,
                                      child: (user.profileImage == null ||
                                          user.profileImage!.isEmpty)
                                          ? Icon(Icons.person,
                                          size: 38.sp, color: cs.primary)
                                          : null,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  fullName,
                                  style: tt.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: cs.onPrimary,
                                    fontSize: 18.sp,
                                  ),
                                ),
                                SizedBox(height: 20.h),

                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildGlassCard(
                                        icon: LucideIcons.badgeCheck,
                                        title: "Reg Code",
                                        value: regCode,
                                        brightness: brightness,
                                        cs: cs,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: _buildGlassCard(
                                        icon: LucideIcons.mail,
                                        title: "Email",
                                        value: email,
                                        brightness: brightness,
                                        cs: cs,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: _buildGlassCard(
                                        icon: LucideIcons.phone,
                                        title: "Phone",
                                        value: phone,
                                        brightness: brightness,
                                        cs: cs,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              /// SECTION TITLE
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 0),
                  child: Text(
                    'Applications & Documents',
                    style: tt.titleMedium?.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: adaptiveColor,
                    ),
                  ),
                ),
              ),

              /// DOCUMENT ROW
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: buildDocumentRow(),
                ),
              ),

              /// MAIN LIST CARDS
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                  child: IntrinsicHeight(
                    child: GlassmorphicContainer(
                      width: double.infinity,
                      height: double.infinity,
                      borderRadius: 20.r,
                      blur: 20,
                      border: 1,
                      linearGradient: LinearGradient(
                        colors: [
                          cs.surface.withOpacity(0.7),
                          cs.surface.withOpacity(0.4),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderGradient: LinearGradient(
                        colors: [
                          cs.outlineVariant.withOpacity(0.4),
                          cs.outlineVariant.withOpacity(0.1),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildListItem(
                            context,
                            icon: LucideIcons.briefcase,
                            title: 'My Applications',
                            subtitle: 'Check your submitted applications',
                            onTap: () =>
                                context.push('/work-abroad/my-applications'),
                            color: adaptiveColor,
                          ),
                          Divider(height: 1, color: cs.outlineVariant.withOpacity(0.4)),
                          _buildListItem(
                            context,
                            icon: LucideIcons.bookmark,
                            title: 'Saved Jobs',
                            subtitle: 'View and manage saved opportunities',
                            onTap: () => context.push('/work-abroad/saved-jobs'),
                            color: adaptiveColor,
                          ),
                          Divider(height: 1, color: cs.outlineVariant.withOpacity(0.4)),
                          _buildListItem(
                            context,
                            icon: LucideIcons.badgeHelp,
                            title: 'FAQs',
                            subtitle: 'Get answers to common questions',
                            onTap: () => context.push('/work-abroad/faq'),
                            color: adaptiveColor,
                          ),
                          Divider(height: 1, color: cs.outlineVariant.withOpacity(0.4)),
                          _buildListItem(
                            context,
                            icon: LucideIcons.lock,
                            title: 'Privacy Policy',
                            subtitle: 'Learn how we protect your data',
                            onTap: () => context.push('/work-abroad/privacy'),
                            color: adaptiveColor,
                          ),
                          Divider(height: 1, color: cs.outlineVariant.withOpacity(0.4)),
                          _buildListItem(
                            context,
                            icon: LucideIcons.headphones,
                            title: 'Support / Report an Issue',
                            subtitle: 'Get help or report problems',
                            onTap: () => context.push('/work-abroad/support'),
                            color: adaptiveColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Glass info card
  Widget _buildGlassCard({
    required IconData icon,
    required String title,
    required String value,
    required Brightness brightness,
    required ColorScheme cs,
  }) {
    final bool isLight = brightness == Brightness.light;

    return GlassmorphicContainer(
      width: double.infinity,
      height: 100.h,
      borderRadius: 16.r,
      blur: 20,
      alignment: Alignment.center,
      border: 1,
      linearGradient: isLight
          ? LinearGradient(
        colors: [cs.primary, cs.primary.withOpacity(0.9)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      )
          : LinearGradient(
        colors: [
          cs.surface.withOpacity(0.6),
          cs.surface.withOpacity(0.3),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderGradient: LinearGradient(
        colors: [
          cs.outlineVariant.withOpacity(0.4),
          cs.outlineVariant.withOpacity(0.1),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20.sp, color: Colors.white),
            SizedBox(height: 6.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// List item
  Widget _buildListItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required VoidCallback onTap,
        required Color color,
      }) {
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Icon(icon, size: 24.sp, color: color),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold, color: color)),
                  SizedBox(height: 2.h),
                  Text(subtitle,
                      style: tt.bodySmall?.copyWith(
                          color: color.withOpacity(0.7))),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: color.withOpacity(0.7)),
          ],
        ),
      ),
    );
  }

  /// Logout confirm
  void _confirmLogout(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool isLoggingOut = false;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              title: Text('Confirm Logout',
                  style: tt.titleLarge?.copyWith(color: cs.onSurface)),
              content: isLoggingOut
                  ? SizedBox(
                  height: 60.h,
                  child: const Center(child: CircularProgressIndicator()))
                  : Text('Are you sure you want to log out?',
                  style: tt.bodyMedium?.copyWith(color: cs.onSurface)),
              actions: isLoggingOut
                  ? []
                  : [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.error,
                    foregroundColor: cs.onError,
                  ),
                  onPressed: () async {
                    setState(() => isLoggingOut = true);
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) {
                      Navigator.pop(context);
                      context.go('/work-abroad/login');
                    }
                  },
                  child: const Text('Log Out'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Loading layout
  Widget _buildLoadingLayout() {
    final cs = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            height: 320.h,
            color: cs.primary,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
