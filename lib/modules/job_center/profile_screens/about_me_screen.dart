import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/user_model.dart';
import 'about_me/personal_details_screen.dart';
import 'about_me/social_profiles_screen.dart';
import 'about_me/skills_interests_screen.dart';
import 'about_me/share_profile_screen.dart';

// Define the User class without WorkExperience and Education

class AboutMeScreen extends StatelessWidget {
  final User user;

  const AboutMeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: colorScheme.primary,
          elevation: 0,
          flexibleSpace: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 50),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.1),
                  ),
                  child: IconButton(
                    icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "About Me",
                  style: textTheme.headlineSmall?.copyWith(
                    fontFamily: 'Cocogoose',
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              AboutMeCard(
                icon: LucideIcons.user,
                title: "Personal Details",
                subTitle: "View and update your personal information",
                press: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PersonalDetailsScreen()),
                ),
              ),
              AboutMeCard(
                icon: LucideIcons.star,
                title: "Skills & Interests",
                subTitle: "Discover your skills and areas of interest",
                press: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SkillsInterestsScreen()),
                ),
              ),
              AboutMeCard(
                icon: LucideIcons.globe,
                title: "Social Profiles",
                subTitle: "Connect your social media accounts",
                press: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SocialProfilesScreen()),
                ),
              ),
              AboutMeCard(
                icon: LucideIcons.share2,
                title: "Share Profile",
                subTitle: "Share your profile with others",
                press: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ShareProfileScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AboutMeCard extends StatelessWidget {
  const AboutMeCard({
    super.key,
    required this.title,
    required this.subTitle,
    required this.icon,
    this.press,
  });

  final String title, subTitle;
  final IconData icon;
  final VoidCallback? press;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: press,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Row(
            children: [
              Icon(icon, size: 24, color: colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'CreatoDisplay',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.6),
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_outlined, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
