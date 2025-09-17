// lib/modules/work_abroad/presentation/screens/work_abroad_document_upload_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:glassmorphism/glassmorphism.dart';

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

    // Adaptive color for texts like "My Applications"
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
              SliverAppBar(
                expandedHeight: 420,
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
                      // ✅ Background pattern
                      Image.asset('assets/wa_bg_2img.png', fit: BoxFit.cover),

                      // ✅ Adaptive overlay
                      Container(
                        color: brightness == Brightness.light
                            ? cs.primary.withOpacity(0.25) // light blue tint
                            : Colors.black.withOpacity(0.45), // dark bluish-grey tint
                      ),

                      // Profile content
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(
                              bottom: 24, left: 16, right: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Avatar
                              GestureDetector(
                                onTap: () => showProfileImageModal(context, ref, user),
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [cs.secondary, cs.primary],
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 50,
                                    backgroundColor: Colors.white, // ✅ always light background
                                    backgroundImage: (user.profileImage != null &&
                                        user.profileImage!.isNotEmpty)
                                        ? NetworkImage(user.profileImage!)
                                        : null,
                                    child: (user.profileImage == null || user.profileImage!.isEmpty)
                                        ? Icon(
                                      Icons.person,
                                      size: 48,
                                      color: cs.primary, // ✅ keep icon brand-colored
                                    )
                                        : null,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              Text(
                                fullName,
                                style: tt.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.onPrimary,
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Row of info cards
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                alignment: WrapAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 110,
                                    child: _buildGlassCard(
                                      icon: LucideIcons.badgeCheck,
                                      title: "Reg Code",
                                      value: regCode,
                                      brightness: brightness,
                                      cs: cs,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 110,
                                    child: _buildGlassCard(
                                      icon: LucideIcons.mail,
                                      title: "Email",
                                      value: email,
                                      brightness: brightness,
                                      cs: cs,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 110,
                                    child: _buildGlassCard(
                                      icon: LucideIcons.phone,
                                      title: "Phone",
                                      value: phone,
                                      brightness: brightness,
                                      cs: cs,
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Section title
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: Text(
                    'Applications & Documents',
                    style: tt.titleMedium?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: adaptiveColor,
                    ),
                  ),
                ),
              ),

              // My Applications shortcut (unchanged)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: GestureDetector(
                    onTap: () => context.push('/work-abroad/my-applications'),
                    child: GlassmorphicContainer(
                      width: double.infinity,
                      height: 100,
                      borderRadius: 16,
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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            // Icon
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: adaptiveColor.withOpacity(0.15),
                              ),
                              child: Icon(
                                LucideIcons.briefcase,
                                size: 28,
                                color: adaptiveColor,
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Texts
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'My Applications',
                                    style: tt.titleSmall?.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: adaptiveColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Check your submitted applications',
                                    style: tt.bodySmall?.copyWith(
                                      color: adaptiveColor.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Icon(Icons.arrow_forward_ios,
                                size: 16,
                                color: adaptiveColor.withOpacity(0.7)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Documents grid
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: buildDocumentGrid(),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Info cards (Reg Code, Email, Phone)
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
      height: 100,
      borderRadius: 16,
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
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: isLight ? Colors.white : Colors.white),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: isLight ? Colors.white70 : Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isLight ? Colors.white : Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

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
                  ? const SizedBox(
                  height: 60,
                  child: Center(child: CircularProgressIndicator()))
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

  Widget _buildLoadingLayout() {
    final cs = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            height: 320,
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
