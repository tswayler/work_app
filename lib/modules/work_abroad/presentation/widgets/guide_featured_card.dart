import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/guide_post.dart';

class GuideFeaturedCard extends StatelessWidget {
  final GuidePost post;
  final VoidCallback onTap;

  const GuideFeaturedCard({super.key, required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final txt = Theme.of(context).textTheme;

    String _formatDate(DateTime d) {
      final mm = d.month.toString().padLeft(2, '0');
      final dd = d.day.toString().padLeft(2, '0');
      return '${d.year}-$mm-$dd';
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant, width: 1.3), // outlined
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Image with gradient, meta chips + glass caption + HERO
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Hero(
                      tag: 'guide-hero-${post.id}',
                      transitionOnUserGestures: true,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: post.heroImage,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            color: cs.surface,
                            alignment: Alignment.center,
                            child: const SizedBox(
                              height: 18, width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: cs.surface,
                            alignment: Alignment.center,
                            child: Icon(Icons.image_not_supported, color: cs.outline),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // top gradient for readability
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.center,
                            colors: [
                              Colors.black.withOpacity(0.08),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // top-left meta chips (continent + date)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Row(
                      children: [
                        if (post.continent.isNotEmpty)
                          _TinyChip(
                            icon: Icons.public,
                            label: post.continent,
                          ),
                        const SizedBox(width: 6),
                        _TinyChip(
                          icon: Icons.calendar_today,
                          iconSize: 12,
                          label: _formatDate(post.publishedAt.toLocal()),
                        ),
                      ],
                    ),
                  ),

                  // compact glass caption (light text)
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: _GlassPanel(
                      borderColor: Colors.white.withOpacity(0.32),
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                      blurSigma: 14,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.flag, size: 14, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                post.country,
                                style: (txt.labelLarge ?? const TextStyle()).copyWith(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              const Icon(Icons.schedule, size: 12, color: Colors.white70),
                              const SizedBox(width: 4),
                              Text(
                                '${post.readMinutes} min',
                                style: (txt.labelSmall ?? const TextStyle()).copyWith(
                                  fontSize: 11,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            post.title,
                            style: (txt.titleMedium ?? const TextStyle()).copyWith(
                              fontSize: 15, // tiny bump vs carousel title
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // ── Excerpt (trim + compact)
              if (post.excerpt.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                  child: Text(
                    post.excerpt,
                    style: txt.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.25,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],

              // ── Tags
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: -8,
                  children: post.tags
                      .map(
                        (t) => Chip(
                      label: Text(t),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable glass panel (blur + translucent gradient + subtle border)
class _GlassPanel extends StatelessWidget {
  final Widget child;
  final double blurSigma;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  const _GlassPanel({
    required this.child,
    this.blurSigma = 16,
    this.borderRadius = 12,
    this.padding = const EdgeInsets.all(10),
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cs.surface.withOpacity(0.24),
                cs.surface.withOpacity(0.14),
              ],
            ),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: (borderColor ?? Colors.white.withOpacity(0.26)),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Tiny translucent chip used on top-left of the image
class _TinyChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final double iconSize;

  const _TinyChip({
    required this.icon,
    required this.label,
    this.iconSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: cs.surface.withOpacity(0.22),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withOpacity(0.28), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: iconSize, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
