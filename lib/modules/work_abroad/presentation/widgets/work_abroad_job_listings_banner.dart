// lib/modules/work_abroad/presentation/widgets/work_abroad_job_listings_banner.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:countup/countup.dart';

import '../../providers/work_abroad_jobs_provider.dart'; // adjust path if needed

class WorkAbroadJobListingsBanner extends ConsumerWidget {
  const WorkAbroadJobListingsBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // AsyncValue for loading/error states
    final jobsAsync = ref.watch(workAbroadJobsProvider);
    // Plain int for count (0 while loading/error)
    final jobCount = ref.watch(jobCountProvider);

    final isLoading = jobsAsync.isLoading;
    final hasError = jobsAsync.hasError;

    return AnimationConfiguration.staggeredList(
      position: 0,
      duration: const Duration(milliseconds: 400),
      child: ScaleAnimation(
        child: FadeInAnimation(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: isDarkMode
                  ? Theme.of(context).colorScheme.surface
                  : const Color(0xFF0056B3),
            ),
            child: Stack(
              children: [
                // Background image with gradient
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: MediaQuery.of(context).size.width / 2.2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.3),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/card_image2.png'),
                        fit: BoxFit.cover,
                      ),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                  ),
                ),

                // Foreground content
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Global Listings",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode
                            ? Colors.white70
                            : const Color(0xFFB3E5FC),
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (isLoading) ...[
                      const Text(
                        "Loading...",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ] else if (hasError) ...[
                      Text(
                        "Failed",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade100,
                        ),
                      ),
                    ] else ...[
                      Countup(
                        begin: 0,
                        end: jobCount.toDouble(),
                        duration: const Duration(seconds: 3),
                        separator: ',',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
