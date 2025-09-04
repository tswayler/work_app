import 'package:flutter/material.dart';

class SafeAvatar extends StatelessWidget {
  final String? src;          // http(s) or asset path, or null
  final String initials;      // e.g. "KM"
  final double size;

  const SafeAvatar({
    super.key,
    required this.initials,
    this.src,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.primary.withOpacity(0.12);

    Widget fallback() => Container(
      width: size, height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    if (src == null || src!.isEmpty) return fallback();

    final isRemote = src!.startsWith('http');

    return ClipOval(
      child: isRemote
          ? Image.network(
        src!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback(),
      )
          : Image.asset(
        src!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback(),
      ),
    );
  }
}
