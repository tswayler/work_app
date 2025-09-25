import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class WorkAbroadSupportTab extends StatelessWidget {
  const WorkAbroadSupportTab({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> supportMessages = [
      {
        "title": "Visa Assistance",
        "message": "Our team will reach out to help with your visa documents."
      },
      {
        "title": "Country Requirements",
        "message": "Here’s a checklist for working in Canada."
      },
      {
        "title": "Interview Preparation",
        "message": "Download the prep guide for your upcoming job interview."
      },
    ];

    return AnimationLimiter(
      child: Column(
        children: AnimationConfiguration.toStaggeredList(
          duration: const Duration(milliseconds: 375),
          childAnimationBuilder: (widget) => SlideAnimation(
            verticalOffset: 50.0,
            child: FadeInAnimation(child: widget),
          ),
          children: List<Widget>.generate(supportMessages.length, (index) {
            final support = supportMessages[index];
            return Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.support_agent, color: Colors.blueAccent),
                  title: Text(
                    support['title']!,
                    style: const TextStyle(
                      fontFamily: 'CreatoDisplay',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    support['message']!,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 14,
                    ),
                  ),
                ),
                if (index < supportMessages.length - 1)
                  Divider(color: Colors.grey.shade300, thickness: 0.5),
              ],
            );
          }),
        ),
      ),
    );
  }
}
