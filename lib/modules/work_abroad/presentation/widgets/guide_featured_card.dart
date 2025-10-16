import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../models/guide_post.dart';

class GuideFeaturedCard extends StatelessWidget {
  final GuidePost? post;                // nullable for shimmer fallback
  final VoidCallback? onTap;
  final bool isLoading;

  /// Top-right actions (bookmark/share)
  final bool showTopActions;
  final bool isBookmarked;
  final VoidCallback? onBookmarkToggle;
  final VoidCallback? onShare;

  const GuideFeaturedCard({
    super.key,
    required this.post,
    required this.onTap,
    this.isLoading = false,
    this.showTopActions = true,
    this.isBookmarked = false,
    this.onBookmarkToggle,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading || post == null) return const _ShimmerFeaturedCard();

    final p = post!;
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
          border: Border.all(color: cs.outlineVariant, width: 1.3),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Image, gradients & overlay UI
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Hero(
                      tag: 'guide-hero-${p.id}',
                      transitionOnUserGestures: true,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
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
                    ),
                  ),

                  // top gradient overlay (for chip legibility)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.center,
                            colors: [
                              Colors.black.withOpacity(0.16),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Top bar: left meta chips + right actions
                  Positioned(
                    left: 10,
                    right: 10,
                    top: 10,
                    child: Row(
                      children: [
                        // LEFT: continent + date chips (wrap to avoid overflow)
                        Flexible(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (p.continent.isNotEmpty)
                                _TinyChip(icon: Icons.public, label: p.continent),
                              _TinyChip(
                                icon: Icons.calendar_today,
                                iconSize: 12,
                                label: _formatDate(p.publishedAt.toLocal()),
                              ),
                            ],
                          ),
                        ),

                        // RIGHT: actions (bookmark/share)
                        if (showTopActions) ...[
                          const SizedBox(width: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _GlassIconButton(
                                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark',
                                icon: isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
                                onTap: onBookmarkToggle,
                              ),
                              const SizedBox(width: 6),
                              _GlassIconButton(
                                tooltip: 'Share',
                                icon: Icons.ios_share,
                                onTap: onShare,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  // ── Bottom dark adaptive glass caption (country + title)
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
                              Expanded(
                                child: Text(
                                  p.country,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: (txt.labelLarge ?? const TextStyle())
                                      .copyWith(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.schedule, size: 12, color: Colors.white70),
                              const SizedBox(width: 4),
                              Text(
                                '${p.readMinutes} min',
                                style: (txt.labelSmall ?? const TextStyle())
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
                            style: (txt.titleMedium ?? const TextStyle())
                                .copyWith(
                              fontSize: 15,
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

              // ── Excerpt
              if (p.excerpt.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                  child: Text(
                    p.excerpt,
                    style: txt.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.25,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

              // ── Tags
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: -8,
                  children: (p.tags.isNotEmpty ? p.tags : const <String>[])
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

//
// ───────────────────────────────────────────────────────────────
// DARKER ADAPTIVE GLASS PANEL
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gradientColors = isDark
        ? [Colors.black.withOpacity(0.45), Colors.black.withOpacity(0.25)]
        : [Colors.black.withOpacity(0.55), Colors.black.withOpacity(0.35)];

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
// TINY META CHIP (top-left)
// ───────────────────────────────────────────────────────────────
//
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final colors = isDark
        ? [Colors.black.withOpacity(0.42), Colors.black.withOpacity(0.22)]
        : [Colors.black.withOpacity(0.54), Colors.black.withOpacity(0.32)];

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withOpacity(0.30), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: iconSize, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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

//
// ───────────────────────────────────────────────────────────────
// GLASS ICON BUTTON (top-right actions)
// ───────────────────────────────────────────────────────────────
//
class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _GlassIconButton({
    required this.icon,
    required this.tooltip,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark
        ? [Colors.black.withOpacity(0.42), Colors.black.withOpacity(0.22)]
        : [Colors.black.withOpacity(0.54), Colors.black.withOpacity(0.32)];

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.30), width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

//
// ───────────────────────────────────────────────────────────────
// SHIMMER BLOCKS
// ───────────────────────────────────────────────────────────────
//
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

class _ShimmerFeaturedCard extends StatelessWidget {
  const _ShimmerFeaturedCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: cs.surfaceVariant.withOpacity(0.3),
      highlightColor: cs.surface.withOpacity(0.55),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant, width: 1.3),
          color: cs.surface,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(color: cs.surfaceVariant.withOpacity(0.3)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 12, width: 220, color: Colors.white),
                    const SizedBox(height: 6),
                    Container(height: 12, width: 160, color: Colors.white),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: -8,
                  children: List.generate(
                    3,
                        (_) => Container(
                      height: 28,
                      width: 70,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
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
