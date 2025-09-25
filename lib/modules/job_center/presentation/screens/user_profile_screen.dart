// lib/modules/job_center/presentation/screens/user_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../auth/auth_provider.dart';
import '../../models/user_model.dart' as user_model;
import '../../providers/user_provider.dart';

class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Transparent status bar
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
      Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
      statusBarBrightness:
      Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
    ));

    final authState = ref.watch(jobCenterAuthProvider);

    // Case 1: Hydrating
    if (!authState.hydrated) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Case 2: Not authenticated → redirect
    if (!authState.isAuthenticated || authState.user == null) {
      Future.microtask(() => context.go('/jobcenter/login'));
      return const SizedBox.shrink();
    }

    // Case 3: Authenticated → load profile
    final userAsync = ref.watch(userProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        top: false,
        child: userAsync.when(
          data: (user) => _ProfileContent(user: user, ref: ref),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error loading profile: $err')),
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final user_model.User user;
  final WidgetRef ref;

  const _ProfileContent({required this.user, required this.ref});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final items = <Widget>[
      // App bar row
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 48),
          Text(
            'Profile',
            style: text.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          IconButton(
            onPressed: () => context.push('/jobcenter/settings'),
            icon: const Icon(LucideIcons.settings2, color: Colors.white),
            tooltip: 'Settings',
          ),
        ],
      ),
      const SizedBox(height: 12),

      // Profile card
      _ProfileCard(
        user: user,
        onEdit: () => context.push('/jobcenter/about-me', extra: user),
      ),
      const SizedBox(height: 20),

      // Account section
      _SectionCard(
        title: 'Account',
        children: [
          _SettingTile(
            icon: LucideIcons.bookmark,
            title: 'Saved Jobs',
            subtitle: 'Your saved job listings',
            onTap: () => context.push('/jobcenter/saved-jobs'),
          ),
          _SettingTile(
            icon: LucideIcons.briefcase,
            title: 'Job Applications',
            subtitle: 'Track your applications',
            onTap: () => context.push('/jobcenter/applications'),
          ),
          _SettingTile(
            icon: LucideIcons.fileText,
            title: 'CV Upload',
            subtitle: 'Manage and upload your CVs',
            onTap: () => context.push('/jobcenter/upload-cv'),
          ),
          _SettingTile(
            icon: LucideIcons.bell,
            title: 'Notifications',
            subtitle: 'Push & email alerts',
            onTap: () => context.push('/jc/notifications'),
          ),
        ],
      ),
      const SizedBox(height: 16),

      // Support section
      _SectionCard(
        title: 'Support',
        children: [
          _SettingTile(
            icon: LucideIcons.headphones,
            title: 'Help & Support',
            subtitle: 'FAQs, contact us',
            onTap: () => context.push('/jobcenter/help-support'),
          ),
          _SettingTile(
            icon: LucideIcons.shield,
            title: 'Privacy Policy',
            subtitle: 'Read our privacy terms',
            onTap: () => context.push('/jobcenter/privacy-policy'),
          ),
        ],
      ),
      const SizedBox(height: 24),

      // Sign out
      FilledButton.tonal(
        onPressed: () async {
          await AuthHelper.handleLogout(context, ref);
        },
        style: FilledButton.styleFrom(
          backgroundColor: Colors.red.withOpacity(0.08),
          foregroundColor: Colors.redAccent,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.logOut, size: 18),
            SizedBox(width: 8),
            Text('Sign out'),
          ],
        ),
      ),
    ];

    return Stack(
      children: [
        // Gradient header
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _headerGradient(context),
              ),
            ),
          ),
        ),

        // Animated content
        SafeArea(
          child: AnimationLimiter(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 420),
                  child: SlideAnimation(
                    verticalOffset: 40,
                    child: FadeInAnimation(child: items[index]),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  List<Color> _headerGradient(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final base = cs.primary;
    final surface = cs.surface;
    final mid = Color.alphaBlend(base.withOpacity(0.35), surface);
    final end = Color.alphaBlend(base.withOpacity(0.08), surface);
    return [base, mid, end];
  }
}

class _ProfileCard extends StatelessWidget {
  final user_model.User user;
  final VoidCallback onEdit;
  const _ProfileCard({required this.user, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    final hasAvatar =
        user.avatar.isNotEmpty && Uri.tryParse(user.avatar)?.isAbsolute == true;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: cs.surfaceContainerHighest,
                    backgroundImage:
                    hasAvatar ? NetworkImage(user.avatar) : null,
                    // 👇 Add fallback
                    child: !hasAvatar
                        ? Icon(LucideIcons.user,
                        size: 30, color: cs.onSurfaceVariant)
                        : null,
                    onBackgroundImageError: (_, __) {
                      // If the network image fails, nothing breaks
                    },
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: InkWell(
                      onTap: onEdit,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: cs.primary,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: cs.surface, width: 2),
                        ),
                        child: Icon(LucideIcons.camera,
                            size: 14, color: cs.onPrimary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${user.firstName} ${user.lastName}',
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        )),
                    const SizedBox(height: 2),
                    Text(user.email,
                        style: text.bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(LucideIcons.pencil, size: 16),
                label: const Text('Edit'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: const [
                _Stat(label: 'Saved', value: '5', icon: LucideIcons.heart),
                _StatDivider(),
                _Stat(label: 'Applied', value: '12', icon: LucideIcons.briefcase),
                _StatDivider(),
                _Stat(label: 'Rating', value: '4.8', icon: LucideIcons.star),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Text(
              title,
              style: text.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
          ),

          // Animate tiles
          AnimationLimiter(
            child: Column(
              children: List.generate(children.length, (index) {
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 350),
                  child: SlideAnimation(
                    horizontalOffset: 20,
                    child: FadeInAnimation(child: children[index]),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool danger;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon,
            color: danger ? Colors.redAccent : cs.primary, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: TextStyle(color: cs.onSurfaceVariant)),
      trailing: Icon(LucideIcons.chevronRight, color: cs.onSurfaceVariant),
      onTap: onTap,
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _Stat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: cs.onSurface),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  )),
              Text(label,
                  style:
                  text.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 1,
      height: 26,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: cs.outlineVariant,
    );
  }
}
