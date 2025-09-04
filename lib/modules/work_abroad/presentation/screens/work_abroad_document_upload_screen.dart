// lib/modules/work_abroad/presentation/screens/work_abroad_document_upload_screen.dart

import 'package:flutter/material.dart';
import 'package:dashed_circular_progress_bar/dashed_circular_progress_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';
import '../../providers/auth_provider.dart';
import '../../providers/work_abroad_user_profile_provider.dart';
import '../widgets/upload_document_cards.dart';
import '../widgets/profile_image_modal.dart';
import 'not_logged_in_view.dart'; // ⬅️ new

class WorkAbroadDocumentUploadScreen extends ConsumerStatefulWidget {
  const WorkAbroadDocumentUploadScreen({super.key});

  @override
  ConsumerState<WorkAbroadDocumentUploadScreen> createState() =>
      _WorkAbroadDocumentUploadScreenState();
}

class _WorkAbroadDocumentUploadScreenState
    extends ConsumerState<WorkAbroadDocumentUploadScreen> {
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => isLoading = false);
    });
  }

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
    final tt = Theme.of(context).textTheme;

    final total = documents.isEmpty ? 1 : documents.length;
    final double overallProgress = documents
        .map((doc) => (doc['progress'] as int?) ?? 0)
        .fold<int>(0, (a, b) => a + b) /
        total;

    return Scaffold(
      body: userAsync.when(
        loading: _buildSkeletonLayout,
        error: (err, _) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showErrorSnackbar('Failed to load profile. Please try again.');
          });
          return _buildSkeletonLayout();
        },
        data: (user) {
          if (user == null) {
            return const NotLoggedInView(); // ⬅️ use the separated widget
          }

          final fullName = '${user.firstName} ${user.lastName}'.trim();
          final email = user.email;
          final phone = user.phoneNumber ?? 'N/A';
          final regCode = user.registrationCode ?? 'No Code';

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 380,
                pinned: true,
                backgroundColor: cs.primary,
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
                      Image.asset('assets/wa_bg_pattern.png', fit: BoxFit.cover),
                      Container(color: Colors.black.withOpacity(0.35)),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DashedCircularProgressBar(
                                width: 110,
                                height: 110,
                                valueNotifier: ValueNotifier<double>(overallProgress),
                                progress: overallProgress,
                                startAngle: 225,
                                sweepAngle: 270,
                                animation: true,
                                backgroundColor: cs.onPrimary.withOpacity(0.24),
                                foregroundColor: cs.secondary,
                                foregroundStrokeWidth: 6,
                                backgroundStrokeWidth: 6,
                                seekSize: 4,
                                seekColor: cs.onPrimary,
                                child: GestureDetector(
                                  onTap: () => showProfileImageModal(context, ref, user),
                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: CircleAvatar(
                                      radius: 36,
                                      backgroundColor: cs.surface,
                                      backgroundImage: (user.profileImage != null &&
                                          user.profileImage!.isNotEmpty)
                                          ? NetworkImage(user.profileImage!)
                                          : null,
                                      child: (user.profileImage == null ||
                                          user.profileImage!.isEmpty)
                                          ? Icon(Icons.person, size: 36, color: cs.primary)
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${overallProgress.toInt()}% Complete',
                                style: tt.labelLarge?.copyWith(
                                  color: cs.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                fullName,
                                style: tt.titleLarge?.copyWith(
                                  color: cs.onPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('Reg Code: $regCode',
                                  style: tt.bodySmall?.copyWith(
                                      color: cs.onPrimary.withOpacity(0.85))),
                              const SizedBox(height: 4),
                              Text(email, style: tt.bodySmall?.copyWith(color: cs.onPrimary)),
                              const SizedBox(height: 4),
                              Text(phone, style: tt.bodySmall?.copyWith(color: cs.onPrimary)),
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
                      color: cs.primary,
                    ),
                  ),
                ),
              ),

              // My Applications shortcut
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: GestureDetector(
                    onTap: () => context.push('/work-abroad/my-applications'),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.work_outline, size: 28, color: cs.onSecondaryContainer),
                          const SizedBox(width: 12),
                          Text(
                            'View My Applications',
                            style: tt.titleSmall?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: cs.onSecondaryContainer,
                            ),
                          ),
                          const Spacer(),
                          Icon(Icons.arrow_forward_ios, size: 16, color: cs.onSecondaryContainer),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Documents grid
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: isLoading ? buildShimmerGrid() : buildDocumentGrid(),
              ),
            ],
          );
        },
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: Text('Confirm Logout', style: tt.titleLarge?.copyWith(color: cs.onSurface)),
              content: isLoggingOut
                  ? const SizedBox(height: 60, child: Center(child: CircularProgressIndicator()))
                  : Text('Are you sure you want to log out?',
                  style: tt.bodyMedium?.copyWith(color: cs.onSurface)),
              actions: isLoggingOut
                  ? []
                  : [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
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

  Widget _buildSkeletonLayout() {
    final cs = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            height: 360,
            color: cs.primary,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/wa_bg_pattern.png',
                  fit: BoxFit.cover,
                  color: Colors.black.withOpacity(0.4),
                  colorBlendMode: BlendMode.darken,
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Shimmer.fromColors(
                      baseColor: cs.onPrimary.withOpacity(0.24),
                      highlightColor: cs.onPrimary.withOpacity(0.38),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: cs.onPrimary.withOpacity(0.24),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(height: 14, width: 120, color: cs.onPrimary.withOpacity(0.24)),
                          const SizedBox(height: 8),
                          Container(height: 12, width: 160, color: cs.onPrimary.withOpacity(0.24)),
                          const SizedBox(height: 6),
                          Container(height: 10, width: 100, color: cs.onPrimary.withOpacity(0.24)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: buildShimmerGrid(),
        ),
      ],
    );
  }
}
