import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CVAddButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const CVAddButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 50,
        width: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.teal.withOpacity(0.5),
        ),
        child: const Icon(
          LucideIcons.plus,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
