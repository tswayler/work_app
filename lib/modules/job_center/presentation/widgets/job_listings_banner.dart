import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart'; // Import the animation package
import 'package:countup/countup.dart'; // Import the countup package

class JobListingsBanner extends StatelessWidget {
  const JobListingsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark; // Check if dark mode is enabled

    return AnimationConfiguration.staggeredList(
      position: 0, // Position in the list
      duration: const Duration(milliseconds: 375), // Animation duration
      child: ScaleAnimation(
        child: FadeInAnimation(
          child: Container(
            width: double.infinity, // Make the banner occupy all available width
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isDarkMode
                  ? Theme.of(context).colorScheme.surface // Dark mode: Use the surface color
                  : const Color(0xFFA8E2A1), // Light mode: Unchanged color
            ),
            child: Stack(
              children: [
                // Positioned image on the right side
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: MediaQuery.of(context).size.width / 2, // Half the width of the container
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent, // Start transparent
                          Colors.green.withOpacity(0.5), // Blend the green color
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/card_image2.png'),
                        fit: BoxFit.cover,
                      ),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                  ),
                ),
                // Content on the left side
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Available Jobs", // Smaller font size
                      style: TextStyle(
                        fontSize: 14, // Smaller font size
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF388E3C), // Darker green color for the top text
                      ),
                    ),
                    const SizedBox(height: 5),
                    Countup(
                      begin: 0,
                      end: 192346,
                      duration: const Duration(seconds: 3),
                      separator: ',',
                      style: const TextStyle(
                        fontSize: 26, // Larger font size
                        fontWeight: FontWeight.w700, // Bolder text for the bottom
                        color: Colors.white,
                      ),
                    ),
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
