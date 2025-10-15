import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/guide_post.dart';

class GuideBlogCard extends StatelessWidget {
  final GuidePost post;
  final VoidCallback onTap;

  const GuideBlogCard({super.key, required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
        // Make both sides the same height, driven by the text side
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch, // ensure full height
            children: [
              // ── Left: image fills entire section (no fixed height)
              SizedBox(
                width: 132, // tweak as you like (120–140 works well)
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                  child: Stack(
                    fit: StackFit.expand, // fill the section
                    children: [
                      // HERO ➜ details header
                      Hero(
                        tag: 'guide-hero-${post.id}',
                        transitionOnUserGestures: true,
                        child: CachedNetworkImage(
                          imageUrl: post.heroImage,
                          fit: BoxFit.cover, // cover = fill & crop if needed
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
                            child: Icon(Icons.image, color: cs.outline),
                          ),
                        ),
                      ),

                      // compact glass strip (country + read time)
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
                                  post.country,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: (txt.labelSmall ?? const TextStyle()).copyWith(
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
                                '${post.readMinutes}m',
                                style: (txt.labelSmall ?? const TextStyle()).copyWith(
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
                        post.title,
                        style: txt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),

                      // Excerpt
                      Text(
                        post.excerpt,
                        style: txt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),

                      // Tags
                      Wrap(
                        spacing: 6,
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

/// Slim glassmorphic strip for thumbnails
class _GlassStrip extends StatelessWidget {
  final Widget child;
  const _GlassStrip({required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                cs.surface.withOpacity(0.28),
                cs.surface.withOpacity(0.14),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withOpacity(0.26), width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: child,
        ),
      ),
    );
  }
}
