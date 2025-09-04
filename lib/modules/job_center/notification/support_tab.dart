import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class SupportTab extends StatelessWidget {
  const SupportTab({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimationLimiter(
      child: AnimationConfiguration.synchronized(
        child: Column(
          children: AnimationConfiguration.toStaggeredList(
            duration: const Duration(milliseconds: 375),
            childAnimationBuilder: (widget) => SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(child: widget),
            ),
            children: List<Widget>.generate(
              3, // Example count, replace with actual data length
                  (index) => Column(
                children: [
                  ListTile(
                    title: Text(
                      "Support Message ${index + 1}",
                      style: const TextStyle(
                        fontFamily: 'CreatoDisplay',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: const Text("This is a sample support message."),
                  ),
                  if (index < 2) // Add a divider except for the last item
                    Divider(color: Colors.grey.shade300, thickness: 0.5),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
