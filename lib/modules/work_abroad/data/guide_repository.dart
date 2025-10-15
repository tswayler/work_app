import '../models/guide_post.dart';
import 'guide_posts_data.dart';

class GuideRepository {
  Future<List<GuidePost>> fetchPosts() async {
    // Swap this for network call when API is ready
    final posts = List<GuidePost>.from(kGuidePostsData);
    posts.sort((a, b) => b.publishedAt.compareTo(a.publishedAt)); // newest first
    return posts;
  }
}
