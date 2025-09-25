// lib/modules/job_center/presentation/screens/job_recommendation_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:lottie/lottie.dart';

import '../../auth/auth_provider.dart';
import '../../providers/auth_provider.dart'; // ✅ use new persistent provider
import '../../profile_screens/about_me/skills_interests_screen.dart';
import '../../providers/recommended_jobs_provider.dart';
import '../../providers/saved_jobs_provider.dart';
import '../widgets/job_recommendation_card.dart';
import 'guest_job_recommendation_screen.dart';

class JobRecommendationScreen extends ConsumerWidget {
  const JobRecommendationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final text = theme.textTheme;

    final authState = ref.watch(jobCenterAuthProvider); // ✅ new auth provider
    final recommendedJobs = ref.watch(recommendedJobsProvider);
    final savedJobs = ref.watch(savedJobsProvider);

    final isDark = theme.brightness == Brightness.dark;
    final logoAsset = isDark
        ? 'assets/images/logo_job_centre1.png'
        : 'assets/images/logo_job_centre3.png';

    // ───────────── Loader until hydrated ─────────────
    if (!authState.hydrated) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // ───────────── Guest view ─────────────
    if (!authState.isAuthenticated || authState.user == null) {
      return const GuestJobRecommendationScreen();
    }

    // ───────────── Empty state ─────────────
    if (recommendedJobs.isEmpty) {
      return _EmptyState(cs: cs, text: text);
    }

    // ───────────── Authenticated state ─────────────
    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          // 🔹 Gradient header with logo
          Container(
            padding: const EdgeInsets.only(top: 48, bottom: 24),
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cs.primary, cs.primary.withOpacity(0.75)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                Image.asset(
                  logoAsset,
                  height: 50,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Text(
                    'Job Centre',
                    style: text.titleLarge?.copyWith(
                      color: cs.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Recommended Jobs",
                  style: text.headlineSmall?.copyWith(
                    color: cs.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // 🔹 Job list
          Expanded(
            child: AnimationLimiter(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: recommendedJobs.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return const Padding(
                      padding: EdgeInsets.only(bottom: 16.0),
                      child: DisclaimerAccordion(),
                    );
                  }

                  final job = recommendedJobs[index - 1];
                  final isSaved = savedJobs.contains(job);

                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 450),
                    child: SlideAnimation(
                      verticalOffset: 50,
                      child: FadeInAnimation(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: JobRecommendationCard(
                            job: job,
                            isSaved: isSaved,
                            onSave: () {
                              ref
                                  .read(savedJobsProvider.notifier)
                                  .toggleJob(job);

                              final message = isSaved
                                  ? 'Removed "${job.title}" from saved jobs.'
                                  : 'Saved "${job.title}" successfully!';
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(message)),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final ColorScheme cs;
  final TextTheme text;

  const _EmptyState({required this.cs, required this.text});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cs.surface,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Lottie.asset(
                'assets/animations/no_result.json',
                height: 160,
                width: 160,
              ),
              const SizedBox(height: 24),
              Text(
                "No Matching Jobs Found",
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                "Try adding more skills or refining your preferences "
                    "to discover matching jobs.",
                style: text.bodyMedium?.copyWith(
                  color: cs.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SkillsInterestsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text("Add Skills"),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: cs.primary, width: 2),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return AnimationConfiguration.staggeredList(
      position: 0,
      duration: const Duration(milliseconds: 350),
      child: SlideAnimation(
        horizontalOffset: 30,
        child: FadeInAnimation(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => setState(() => isExpanded = !isExpanded),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "⚠ Disclaimer",
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                        ),
                      ),
                      Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: Colors.redAccent,
                      ),
                    ],
                  ),
                ),
                if (isExpanded)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      "The jobs presented here are generated based on your "
                          "preferences and skills, but this is not the actual job list "
                          "or job search platform. Please explore verified job "
                          "platforms for accurate listings.",
                      style: text.bodyMedium?.copyWith(
                        color: cs.onSurface.withOpacity(0.7),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
