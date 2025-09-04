import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:lottie/lottie.dart';

import '../../auth/auth_state_notifier.dart';
import '../../profile_screens/about_me/skills_interests_screen.dart';
import '../../providers/recommended_jobs_provider.dart';
import '../../providers/saved_jobs_provider.dart';


import 'guest_job_recommendation_screen.dart';
import '../widgets/job_recommendation_card.dart';


class JobRecommendationScreen extends ConsumerWidget {
  const JobRecommendationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Retrieve theme data
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Authentication state
    final authStatus = ref.watch(authStateProvider);
    final recommendedJobs = ref.watch(recommendedJobsProvider);
    final savedJobs = ref.watch(savedJobsProvider);

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final logoAsset = isDarkMode
        ? 'assets/logo_job_centre3.png'
        : 'assets/logo_job_centre1.png';

    // Authenticated user job recommendations screen
    Widget authenticatedJobRecommendations() {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor, // Match app bar
        appBar: AppBar(
          title: Image.asset(
            logoAsset,
            height: 40,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Text(
                'Job Centre',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colorScheme.primary,
                ),
              );
            },
          ),
          centerTitle: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          iconTheme: IconThemeData(color: colorScheme.primary),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: recommendedJobs.length + 1, // +1 for DisclaimerAccordion
          itemBuilder: (context, index) {
            if (index == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 16.0),
                child: DisclaimerAccordion(),
              );
            } else {
              final job = recommendedJobs[index - 1];
              final isSaved = savedJobs.contains(job);

              return AnimationConfiguration.staggeredList(
                position: index - 1,
                duration: const Duration(milliseconds: 500),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: JobRecommendationCard(
                        job: job,
                        isSaved: isSaved,
                        onSave: () {
                          ref.read(savedJobsProvider.notifier).toggleJob(job);

                          final message = isSaved
                              ? 'Removed "${job.title}" from saved jobs.'
                              : 'Saved "${job.title}" successfully!';

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(message)),
                          );
                        },
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Opening details for "${job.title}".')),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            }
          },
        ),
      );
    }

    // No jobs found screen
    Widget noJobsFound() {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor, // Match app bar
        appBar: AppBar(
          title: const Text('Job Centre'),
          centerTitle: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          iconTheme: IconThemeData(color: colorScheme.primary),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Lottie.asset(
                'assets/animations/no_result.json',
                height: 150,
                width: 150,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              Text(
                'No Matching Jobs Found',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Try adding more skills or refining your preferences to discover matching jobs.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 32),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SkillsInterestsScreen()),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: colorScheme.primary, width: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Add Skills',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Main build return
    return authStatus == AuthStatus.guest
        ? const GuestJobRecommendationScreen()
        : recommendedJobs.isEmpty
        ? noJobsFound()
        : authenticatedJobRecommendations();
  }
}

class DisclaimerAccordion extends StatefulWidget {
  const DisclaimerAccordion({super.key});

  @override
  State<DisclaimerAccordion> createState() => _DisclaimerAccordionState();
}

class _DisclaimerAccordionState extends State<DisclaimerAccordion> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => isExpanded = !isExpanded),
          child: Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Disclaimer',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                Icon(
                  isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Text(
                'The jobs presented here are generated based on your preferences and skills, '
                    'but this is not the actual job list or job search platform. '
                    'Please explore verified job platforms for accurate listings.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
