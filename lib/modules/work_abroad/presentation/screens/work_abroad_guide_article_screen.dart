import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/guide_post.dart';
import '../../providers/guide_posts_provider.dart';

class WorkAbroadGuideArticleScreen extends ConsumerWidget {
  final String id;
  final GuidePost? initial; // optional: when passed via state.extra

  const WorkAbroadGuideArticleScreen({
    super.key,
    required this.id,
    this.initial,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final txt = Theme.of(context).textTheme;

    final post = initial ?? ref.watch(guidePostByIdProvider(id));

    if (post == null) {
      // Still loading list? Show lightweight loader
      final postsAsync = ref.watch(guidePostsProvider);
      return Scaffold(
        appBar: AppBar(title: const Text('Guide')),
        body: postsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Failed to load article: $e')),
          data: (_) => const Center(child: Text('Article not found')),
        ),
      );
    }

    String _formatDate(DateTime d) {
      // Simple yyyy-mm-dd; switch to intl if you already depend on it
      final mm = d.month.toString().padLeft(2, '0');
      final dd = d.day.toString().padLeft(2, '0');
      return '${d.year}-$mm-$dd';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(post.country),
        actions: [
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.ios_share),
            onPressed: () {
              // hook your share plugin here (e.g., share_plus)
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share coming soon')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          // ── Hero image with gradient + glass caption
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Hero(
                  tag: 'guide-hero-${post.id}',
                  transitionOnUserGestures: true,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CachedNetworkImage(
                      imageUrl: post.heroImage,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: cs.surface,
                        alignment: Alignment.center,
                        child: const SizedBox(
                          height: 22, width: 22,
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

              // top gradient for readability (and status bar)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.center,
                        colors: [
                          Colors.black.withOpacity(0.06),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // glass caption
              Positioned(
                left: 12, right: 12, bottom: 12,
                child: _Glass(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.title,
                        style: txt.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.flag, size: 14, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            post.country,
                            style: txt.labelLarge?.copyWith(color: Colors.white),
                          ),
                          const Spacer(),
                          const Icon(Icons.schedule, size: 14, color: Colors.white70),
                          const SizedBox(width: 4),
                          Text(
                            '${post.readMinutes} min',
                            style: txt.labelSmall?.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Meta chips (continent / date / read time)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: -8,
              children: [
                if ((post.continent).isNotEmpty)
                  Chip(
                    avatar: const Icon(Icons.public, size: 16),
                    label: Text(post.continent),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                Chip(
                  avatar: const Icon(Icons.calendar_today, size: 14),
                  label: Text(_formatDate(post.publishedAt.toLocal())),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                Chip(
                  avatar: const Icon(Icons.timer, size: 16),
                  label: Text('${post.readMinutes} min read'),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
          ),

          // ── Excerpt
          if (post.excerpt.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                post.excerpt,
                style: txt.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ),

          // ── Content blocks (placeholder)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Requirements checklist',
                    style: txt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const _ChecklistTile(text: 'Valid passport (6+ months)'),
                const _ChecklistTile(text: 'Employment contract / offer letter'),
                const _ChecklistTile(text: 'Qualification/credential assessment'),
                const _ChecklistTile(text: 'Health insurance'),
                const _ChecklistTile(text: 'Proof of funds'),
                const SizedBox(height: 16),
                Text('Tips', style: txt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  'Book language/medical tests early and keep scanned PDFs of all documents. Ensure names match across all paperwork.',
                  style: txt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),

          // ── Tags
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Wrap(
              spacing: 8, runSpacing: -8,
              children: post.tags.map((t) => Chip(label: Text(t))).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glass extends StatelessWidget {
  final Widget child;
  const _Glass({required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [cs.surface.withOpacity(0.28), cs.surface.withOpacity(0.16)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withOpacity(0.28), width: 1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  final String text;
  const _ChecklistTile({required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 18, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
