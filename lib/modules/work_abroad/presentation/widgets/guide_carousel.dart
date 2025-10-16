import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../models/guide_post.dart';

class GuideCarousel extends StatefulWidget {
  final List<GuidePost> posts;
  final void Function(GuidePost) onTap;

  /// When true, shows shimmer skeleton cards even if [posts] is empty.
  final bool isLoading;

  const GuideCarousel({
    super.key,
    required this.posts,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  State<GuideCarousel> createState() => _GuideCarouselState();
}

class _GuideCarouselState extends State<GuideCarousel> {
  final _controller = PageController(viewportFraction: 0.9);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ────────────────────────────
    // SHIMMER LOADING STATE
    // ────────────────────────────
    if (widget.isLoading) {
      return Column(
        children: [
          SizedBox(
            height: 220,
            child: ListView.separated(
              padding: EdgeInsets.zero,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Padding(
                padding: EdgeInsets.only(
                  left: i == 0 ? 0 : 8,
                  right: i == 2 ? 0 : 8,
                ),
                child: const _ShimmerCard(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final active = i == 0;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: active ? 18 : 6,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(6),
                ),
              );
            }),
          ),
        ],
      );
    }

    // ────────────────────────────
    // EMPTY STATE
    // ────────────────────────────
    if (widget.posts.isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    final txt = Theme.of(context).textTheme;

    // ────────────────────────────
    // MAIN CAROUSEL
    // ────────────────────────────
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: widget.posts.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) {
              final p = widget.posts[i];

              final edgePadding = EdgeInsets.only(
                left: i == 0 ? 0 : 8,
                right: i == widget.posts.length - 1 ? 0 : 8,
              );

              return Padding(
                padding: edgePadding,
                child: InkWell(
                  onTap: () => widget.onTap(p),
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cs.outlineVariant, width: 1.3),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        children: [
                          // ── Background Image (Hero)
                          Positioned.fill(
                            child: Hero(
                              tag: 'guide-hero-${p.id}',
                              transitionOnUserGestures: true,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: CachedNetworkImage(
                                  imageUrl: p.heroImage,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => const _ShimmerImage(),
                                  errorWidget: (_, __, ___) => Container(
                                    color: cs.surface,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.image_not_supported,
                                      color: cs.outline,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // ── Glass Caption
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
                                      const Icon(Icons.flag,
                                          size: 14, color: Colors.white),
                                      const SizedBox(width: 6),
                                      Text(
                                        p.country,
                                        style: (txt.labelLarge ??
                                            const TextStyle())
                                            .copyWith(
                                          fontSize: 12,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      const Icon(Icons.schedule,
                                          size: 12, color: Colors.white70),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${p.readMinutes} min',
                                        style: (txt.labelSmall ??
                                            const TextStyle())
                                            .copyWith(
                                          fontSize: 11,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    p.title,
                                    style: (txt.titleMedium ??
                                        const TextStyle())
                                        .copyWith(
                                      fontSize: 14.5,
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
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // ── Page Dots
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.posts.length, (i) {
            final active = i == _index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              width: active ? 18 : 6,
              decoration: BoxDecoration(
                color: active ? cs.primary : cs.outlineVariant,
                borderRadius: BorderRadius.circular(6),
              ),
            );
          }),
        ),
      ],
    );
  }
}

//
// ───────────────────────────────────────────────────────────────
// GLASS PANEL — DARKER ADAPTIVE VERSION
// ───────────────────────────────────────────────────────────────
//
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // darker background for light mode, softer for dark mode
    final gradientColors = isDark
        ? [
      Colors.black.withOpacity(0.45),
      Colors.black.withOpacity(0.25),
    ]
        : [
      Colors.black.withOpacity(0.55),
      Colors.black.withOpacity(0.35),
    ];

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
              colors: gradientColors,
            ),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: (borderColor ?? Colors.white.withOpacity(0.25)),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

//
// ───────────────────────────────────────────────────────────────
// SHIMMER PLACEHOLDERS
// ───────────────────────────────────────────────────────────────
//
class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: cs.surfaceVariant.withOpacity(0.3),
      highlightColor: cs.surface.withOpacity(0.55),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: 220,
        decoration: BoxDecoration(
          color: cs.surfaceVariant.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant, width: 1.3),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: cs.surface.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.26), width: 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerImage extends StatelessWidget {
  const _ShimmerImage();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: cs.surfaceVariant.withOpacity(0.3),
      highlightColor: cs.surface.withOpacity(0.55),
      child: Container(color: cs.surfaceVariant.withOpacity(0.35)),
    );
  }
}
