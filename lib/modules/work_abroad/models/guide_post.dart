import 'dart:convert';

class GuidePost {
  final String id;
  final String country;
  final String continent; // NEW
  final String title;
  final String excerpt;
  final String heroImage;
  final List<String> tags;
  final int readMinutes;
  final DateTime publishedAt;
  final bool isTop;       // → carousel
  final bool isFeatured;  // → featured card

  const GuidePost({
    required this.id,
    required this.country,
    required this.continent, // NEW
    required this.title,
    required this.excerpt,
    required this.heroImage,
    required this.tags,
    required this.readMinutes,
    required this.publishedAt,
    required this.isTop,
    required this.isFeatured,
  });

  factory GuidePost.fromMap(Map<String, dynamic> map) => GuidePost(
    id: map['id'] as String,
    country: map['country'] as String,
    continent: map['continent'] as String? ?? 'Global', // backwards safe
    title: map['title'] as String,
    excerpt: map['excerpt'] as String,
    heroImage: map['heroImage'] as String,
    tags: (map['tags'] as List<dynamic>).map((e) => e.toString()).toList(),
    readMinutes: (map['readMinutes'] as num).toInt(),
    publishedAt: DateTime.parse(map['publishedAt'] as String),
    isTop: (map['isTop'] as bool?) ?? false,
    isFeatured: (map['isFeatured'] as bool?) ?? false,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'country': country,
    'continent': continent, // NEW
    'title': title,
    'excerpt': excerpt,
    'heroImage': heroImage,
    'tags': tags,
    'readMinutes': readMinutes,
    'publishedAt': publishedAt.toIso8601String(),
    'isTop': isTop,
    'isFeatured': isFeatured,
  };

  static List<GuidePost> listFromJson(String jsonStr) {
    final decoded = json.decode(jsonStr) as List<dynamic>;
    return decoded.map((e) => GuidePost.fromMap(e as Map<String, dynamic>)).toList();
  }
}
