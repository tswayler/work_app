import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../models/guide_post.dart';
import '../../providers/guide_posts_provider.dart';
import '../widgets/guide_carousel.dart';
import '../widgets/guide_featured_card.dart';
import '../widgets/guide_blog_card.dart';

class WorkAbroadGuideScreen extends ConsumerWidget {
  const WorkAbroadGuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final postsAsync = ref.watch(guidePostsProvider);
    final categories = const [
      'All',
      'Visas',
      'Language',
      'Healthcare',
      'Documents',
      'Finance'
    ];
    final activeCategory = ref.watch(guideCategoryProvider);

    void _open(BuildContext ctx, GuidePost p) {
      ctx.push('/work-abroad/guide/article/${p.id}', extra: p);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Country Readiness Guide')),
      body: postsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load guide: $e')),
        data: (_) {
          final top = ref.watch(topCarouselPostsProvider);
          final featured = ref.watch(featuredGuidePostsProvider);
          final regular = ref.watch(regularGuidePostsProvider);

          return AnimationLimiter(
            child: CustomScrollView(
              slivers: [
                // ── Top Carousel
                if (top.isNotEmpty)
                  SliverToBoxAdapter(
                    child: AnimationConfiguration.staggeredList(
                      position: 0,
                      duration: const Duration(milliseconds: 400),
                      child: SlideAnimation(
                        verticalOffset: 30,
                        child: FadeInAnimation(
                          child: Padding(
                            padding:
                            const EdgeInsets.fromLTRB(16, 16, 16, 8),
                            child: GuideCarousel(
                              posts: top,
                              onTap: (p) => _open(context, p),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // ── Categories
                SliverToBoxAdapter(
                  child: AnimationConfiguration.staggeredList(
                    position: 1,
                    duration: const Duration(milliseconds: 400),
                    child: FadeInAnimation(
                      child: SizedBox(
                        height: 48,
                        child: ListView.separated(
                          padding:
                          const EdgeInsets.symmetric(horizontal: 12),
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (_, i) {
                            final c = categories[i];
                            final selected = c == activeCategory;
                            return ChoiceChip(
                              label: Text(c),
                              selected: selected,
                              onSelected: (_) => ref
                                  .read(guideCategoryProvider.notifier)
                                  .state = c,
                              labelStyle: TextStyle(
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            );
                          },
                          separatorBuilder: (_, __) =>
                          const SizedBox(width: 8),
                          itemCount: categories.length,
                        ),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),

                // ── Featured cards
                if (featured.isNotEmpty)
                  SliverList.builder(
                    itemCount: featured.length,
                    itemBuilder: (context, i) {
                      final post = featured[i];
                      return AnimationConfiguration.staggeredList(
                        position: i + 2,
                        duration: const Duration(milliseconds: 350),
                        child: SlideAnimation(
                          verticalOffset: 40,
                          child: FadeInAnimation(
                            child: Padding(
                              padding:
                              const EdgeInsets.fromLTRB(16, 8, 16, 8),
                              child: GuideFeaturedCard(
                                post: post,
                                onTap: () => _open(context, post),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                if (regular.isNotEmpty)
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),

                // ── Regular blog cards (horizontal rail)
                if (regular.isNotEmpty)
                  SliverToBoxAdapter(
                    child: AnimationConfiguration.staggeredList(
                      position: 20,
                      duration: const Duration(milliseconds: 400),
                      child: SlideAnimation(
                        horizontalOffset: 30,
                        child: FadeInAnimation(
                          child: _HorizontalBlogRail(
                            posts: regular,
                            onTap: (p) => _open(context, p),
                          ),
                        ),
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        },
      ),
      backgroundColor: cs.surface,
    );
  }
}

/// ───────────────────────────────────────────────────────────────────────────
/// HORIZONTAL RAIL FOR REGULAR BLOG CARDS
/// ───────────────────────────────────────────────────────────────────────────
class _HorizontalBlogRail extends StatelessWidget {
  final List<GuidePost> posts;
  final void Function(GuidePost) onTap;

  const _HorizontalBlogRail({
    required this.posts,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) return const SizedBox.shrink();

    final screenWidth = MediaQuery.sizeOf(context).width;
    final itemWidth = (screenWidth * 0.9).clamp(280.0, 640.0);
    const railHeight = 156.0;

    return AnimationLimiter(
      child: SizedBox(
        height: railHeight,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: posts.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (ctx, i) {
            final p = posts[i];
            return AnimationConfiguration.staggeredList(
              position: i,
              duration: const Duration(milliseconds: 350),
              child: SlideAnimation(
                horizontalOffset: 40,
                child: FadeInAnimation(
                  child: SizedBox(
                    width: itemWidth,
                    height: railHeight,
                    child: GuideBlogCard(
                      post: p,
                      onTap: () => onTap(p),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
