import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/guide_repository.dart';
import '../models/guide_post.dart';

// Repository
final guideRepositoryProvider = Provider<GuideRepository>((ref) => GuideRepository());

// Load posts
final guidePostsProvider = FutureProvider<List<GuidePost>>((ref) async {
  final repo = ref.watch(guideRepositoryProvider);
  return repo.fetchPosts();
});

// Category filter state
final guideCategoryProvider = StateProvider<String>((ref) => 'All');

// Filtered by category
final filteredGuidePostsProvider = Provider<List<GuidePost>>((ref) {
  final asyncPosts = ref.watch(guidePostsProvider);
  final category = ref.watch(guideCategoryProvider);
  return asyncPosts.maybeWhen(
    data: (posts) => category == 'All'
        ? posts
        : posts.where((p) => p.tags.contains(category)).toList(),
    orElse: () => const <GuidePost>[],
  );
});

// Section splits
final topCarouselPostsProvider = Provider<List<GuidePost>>((ref) {
  final posts = ref.watch(filteredGuidePostsProvider);
  return posts.where((p) => p.isTop).toList();
});

final featuredGuidePostsProvider = Provider<List<GuidePost>>((ref) {
  final posts = ref.watch(filteredGuidePostsProvider);
  return posts.where((p) => p.isFeatured && !p.isTop).toList();
});

final regularGuidePostsProvider = Provider<List<GuidePost>>((ref) {
  final posts = ref.watch(filteredGuidePostsProvider);
  return posts.where((p) => !p.isTop && !p.isFeatured).toList();
});

// Lookup a single post by id (returns null if not found)
final guidePostByIdProvider = Provider.family<GuidePost?, String>((ref, id) {
  final asyncPosts = ref.watch(guidePostsProvider);
  return asyncPosts.maybeWhen(
    data: (posts) {
      for (final p in posts) {
        if (p.id == id) return p;
      }
      return null;
    },
    orElse: () => null,
  );
});