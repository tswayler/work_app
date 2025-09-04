import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart'; // Import GoRouter
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../auth/auth_helper.dart';
import '../../models/user_model.dart' as user_model;
import '../../notification/notification_screen.dart';
import '../../profile_screens/about_me_screen.dart' as about_me_screen;
import '../../profile_screens/cv_upload_screen.dart';
import '../../profile_screens/helpful_support_screen.dart';
import '../../profile_screens/job_application_screen.dart';
import '../../profile_screens/privacy_policy_screen.dart';
import '../../profile_screens/saved_jobs_screen.dart';
import '../../profile_screens/settings_screen.dart';
import '../../providers/user_provider.dart';



class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);

    return Scaffold(
      body: SafeArea(
        child: userAsync.when(
          data: (user) => _UserProfileContent(user: user),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error loading profile: $err')),
        ),
      ),
    );
  }
}

class _UserProfileContent extends StatelessWidget {
  final user_model.User user;

  const _UserProfileContent({required this.user});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          UserData(user: user),
          CVUploadCard(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CVUploadScreen()),
              );
            },
          ),
          ProfileMenuOptions(user: user),
        ],
      ),
    );
  }
}

class UserData extends StatelessWidget {
  final user_model.User user;

  const UserData({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final fullName = '${user.firstName} ${user.otherName.trim().isNotEmpty ? '${user.otherName.trim()[0]}.' : ''} ${user.lastName}'.trim();
    final hasAvatar = user.avatar.isNotEmpty && Uri.tryParse(user.avatar)?.hasAbsolutePath == true;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (hasAvatar)
            CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(user.avatar),
            )
          else
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, size: 40, color: Colors.white),
            ),
          const SizedBox(height: 16),
          Text(
            fullName,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            user.email,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            user.bio.isNotEmpty ? user.bio : 'No bio available',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class CVUploadCard extends StatelessWidget {
  final VoidCallback onTap;

  const CVUploadCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.fileText, size: 24, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Upload Your CV",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Navigate to upload your CV.",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileMenuOptions extends ConsumerWidget {
  final user_model.User user;

  const ProfileMenuOptions({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Map<String, dynamic>> menuItems = [
      {'title': 'About Me', 'icon': LucideIcons.user, 'screen': about_me_screen.AboutMeScreen(user: user)},
      {'title': 'Notification', 'icon': LucideIcons.bell, 'screen': const NotificationsScreen()},
      {'title': 'Settings', 'icon': LucideIcons.settings, 'screen': const SettingsScreen()},
      {'title': 'Saved Jobs', 'icon': LucideIcons.bookmark, 'screen': const SavedJobsScreen()},
      {'title': 'Job Applications', 'icon': LucideIcons.briefcase, 'screen': const JobApplicationsScreen()},
      {'title': 'Privacy Policy', 'icon': LucideIcons.shield, 'screen': const PrivacyPolicyScreen()},
      {'title': 'Help & Support', 'icon': LucideIcons.headphones, 'screen': const HelpSupportScreen()},
    ];

    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: Theme.of(context).dividerColor,
        ),
      ),
      child: Column(
        children: [
          ...menuItems.map((item) => ProfileListTile(
            title: item['title'],
            icon: item['icon'],
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => item['screen']),
            ),
          )),
          ProfileListTile(
            title: 'Logout',
            icon: LucideIcons.logOut,
            onTap: () => _showLogoutConfirmationDialog(context, ref),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Confirm Logout"),
          content: const Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _handleLogout(context, ref);
              },
              child: const Text("Logout", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    await AuthHelper.handleLogout(context, ref);
    context.go('/dashboard/home'); // Navigate to home screen after logout
  }
}

class ProfileListTile extends StatelessWidget {
  final void Function() onTap;
  final IconData icon;
  final String title;

  const ProfileListTile({
    super.key,
    required this.onTap,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.0),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Icon(icon, color: Theme.of(context).iconTheme.color),
              const SizedBox(width: 16),
              Text(title, style: Theme.of(context).textTheme.bodyLarge),
              const Spacer(),
              const Icon(LucideIcons.chevronRight),
            ],
          ),
        ),
      ),
    );
  }
}
