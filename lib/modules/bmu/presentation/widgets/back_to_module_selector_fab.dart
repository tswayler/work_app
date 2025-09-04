import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart'; // ✅ Correct package

class BackToModuleSelectorFAB extends StatelessWidget {
  const BackToModuleSelectorFAB({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(100),
      onTap: () => context.go('/dashboard/home'),
      child: Container(
        padding: const EdgeInsets.all(12),
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.2), // semi-transparent dark bg
        ),
        child: Icon(
          LucideIcons.betweenHorizontalEnd, // ✅ valid icon name from lucide_icons_flutter
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
