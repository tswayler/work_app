import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AddIconButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const AddIconButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.teal.withOpacity(0.5),
      ),
      child: IconButton(
        icon: const Icon(LucideIcons.plus, color: Colors.white),
        onPressed: onPressed ?? () {
          // Default action if not provided
        },
      ),
    );
  }
}
