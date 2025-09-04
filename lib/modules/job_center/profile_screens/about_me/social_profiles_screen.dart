import 'package:flutter/material.dart';
import '../../presentation/widgets/about_me_app_bar.dart';


class SocialProfilesScreen extends StatelessWidget {
  const SocialProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AboutMeAppBar(
        title: "Social Profiles",
        onBackPressed: () => Navigator.of(context).pop(), // Handle back navigation
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Connect Your Social Media Accounts",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Easily connect and manage your social profiles for a seamless experience.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 20),

            // Social Media Cards
            SocialProfileCard(
              platform: "Facebook",
              link: "www.facebook.com",
              press: () {
                // Add logic for connecting Facebook
              },
            ),
            SocialProfileCard(
              platform: "Twitter",
              link: "www.twitter.com",
              press: () {
                // Add logic for connecting Twitter
              },
            ),
            SocialProfileCard(
              platform: "LinkedIn",
              link: "www.linkedin.com",
              press: () {
                // Add logic for connecting LinkedIn
              },
            ),
            SocialProfileCard(
              platform: "Instagram",
              link: "www.instagram.com",
              press: () {
                // Add logic for connecting Instagram
              },
            ),
          ],
        ),
      ),
    );
  }
}

class SocialProfileCard extends StatelessWidget {
  final String platform;
  final String link;
  final VoidCallback press;

  const SocialProfileCard({
    super.key,
    required this.platform,
    required this.link,
    required this.press,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: press,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.teal.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.teal.shade100),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  platform,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              // Subtle official link text on the right
              Text(
                link,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
            ],
          ),
        ),
      ),
    );
  }
}
