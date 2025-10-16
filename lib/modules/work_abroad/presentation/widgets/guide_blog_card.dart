import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

import '../../models/guide_post.dart';

class GuideBlogCard extends StatelessWidget {
  final GuidePost? post; // nullable for skeleton state
  final VoidCallback? onTap;
  final bool isLoading;

  const GuideBlogCard({
    super.key,
    required this.post,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading || post == null) {
      return const _ShimmerBlogCard();
    }

    final p = post!;
    final cs = Theme.of(context).colorScheme;
    final txt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outlineVariant, width: 1.2),
        ),
        // match heights by text side
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Left: image fills section
              SizedBox(
                width: 132,
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // HERO to details
                      Hero(
                        tag: 'guide-hero-${p.id}',
                        transitionOnUserGestures: true,
                        child: CachedNetworkImage(
                          imageUrl: p.heroImage,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const _ShimmerImage(),
                          errorWidget: (_, __, ___) => Container(
                            color: cs.surface,
                            alignment: Alignment.center,
                            child: Icon(Icons.image_not_supported, color: cs.outline),
                          ),
                        ),
                      ),
                      // ── Darker adaptive glass strip
                      Positioned(
                        left: 6,
                        right: 6,
                        bottom: 6,
                        child: _GlassStrip(
                          child: Row(
                            children: [
                              const Icon(Icons.flag, size: 12, color: Colors.white),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  p.country,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: (txt.labelSmall ?? const TextStyle())
                                      .copyWith(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    height: 1.0,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.schedule, size: 11, color: Colors.white70),
                              const SizedBox(width: 3),
                              Text(
                                '${p.readMinutes}m',
                                style: (txt.labelSmall ?? const TextStyle())
                                    .copyWith(
                                  fontSize: 10.5,
                                  color: Colors.white70,
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Right: texts
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        p.title,
                        style: txt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),

                      // Excerpt
                      if (p.excerpt.isNotEmpty)
                        Text(
                          p.excerpt,
                          style: txt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (p.excerpt.isNotEmpty) const SizedBox(height: 8),

                      // Tags
                      Wrap(
                        spacing: 6,
                        runSpacing: -8,
                        children: (p.tags.isNotEmpty ? p.tags : const <String>[])
                            .map(
                              (t) => Chip(
                            label: Text(t),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                          ),
                        )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Darker adaptive glassmorphic strip (matches carousel/featured style)
class _GlassStrip extends StatelessWidget {
  final Widget child;
  const _GlassStrip({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final colors = isDark
        ? [Colors.black.withOpacity(0.42), Colors.black.withOpacity(0.22)]
        : [Colors.black.withOpacity(0.54), Colors.black.withOpacity(0.32)];

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withOpacity(0.28), width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Shimmer block used while the image is loading
class _ShimmerImage extends StatelessWidget {
  const _ShimmerImage();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: cs.surfaceVariant.withOpacity(0.30),
      highlightColor: cs.surface.withOpacity(0.55),
      child: Container(color: cs.surfaceVariant.withOpacity(0.35)),
    );
  }
}

/// Full-card shimmer skeleton
class _ShimmerBlogCard extends StatelessWidget {
  const _ShimmerBlogCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Shimmer.fromColors(
      baseColor: cs.surfaceVariant.withOpacity(0.30),
      highlightColor: cs.surface.withOpacity(0.55),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outlineVariant, width: 1.2),
          color: cs.surface,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // left image block
              SizedBox(
                width: 132,
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                  child: Container(color: cs.surfaceVariant.withOpacity(0.35)),
                ),
              ),
              // right text blocks
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 14, width: 220, color: Colors.white),
                      const SizedBox(height: 8),
                      Container(height: 12, width: 260, color: Colors.white),
                      const SizedBox(height: 6),
                      Container(height: 12, width: 200, color: Colors.white),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: -8,
                        children: List.generate(
                          3,
                              (_) => Container(
                            height: 28,
                            width: 60,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
