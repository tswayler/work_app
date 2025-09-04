import 'package:flutter/material.dart';
import 'package:ticket_widget/ticket_widget.dart';

class WATicketCard extends StatelessWidget {
  final Widget child;
  final double? height;              // optional: clamp in parent if needed
  final EdgeInsetsGeometry? padding; // default smart padding
  final String? watermarkAsset;      // optional watermark in the center
  final double watermarkOpacity;

  const WATicketCard({
    super.key,
    required this.child,
    this.height,
    this.padding,
    this.watermarkAsset,
    this.watermarkOpacity = 0.08,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return TicketWidget(
      width: double.infinity,
      height: height ?? 520,
      isCornerRounded: true,
      padding: padding ?? const EdgeInsets.fromLTRB(24, 50, 24, 30),
      color: cs.surface, // scheme-driven background
      child: Stack(
        children: [
          if (watermarkAsset != null)
            Positioned.fill(
              child: Opacity(
                opacity: watermarkOpacity,
                child: Center(
                  child: Image.asset(
                    watermarkAsset!,
                    width: 180,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          // content
          SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: child,
          ),
        ],
      ),
    );
  }
}
