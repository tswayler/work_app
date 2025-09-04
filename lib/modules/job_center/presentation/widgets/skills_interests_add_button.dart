import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SkillsInterestsAddButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const SkillsInterestsAddButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed ?? () {
        // Default action if onPressed is not provided
        print("Add button pressed!");
      },
      child: Container(
        height: 50,
        width: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.teal.withOpacity(0.5), // Translucent teal
        ),
        child: const Icon(
          LucideIcons.plus,
          color: Colors.white,
          size: 24, // Keep the same size as in CVAddButton
        ),
      ),
    );
  }
}
