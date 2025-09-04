class WorkAbroadJobModel {
  final int id;
  final String title;
  final String companyName;
  final int categoryId;
  final int continentId;

  /// ✅ Optional names (from nested objects)
  final String? categoryName;
  final String? continentName;

  final String? region;
  final String country;
  final String? salary;
  final String? ageRange;
  final String? summary;
  final String? logoUrl;
  final DateTime postedDate;
  final DateTime expirationDate;

  WorkAbroadJobModel({
    required this.id,
    required this.title,
    required this.companyName,
    required this.categoryId,
    required this.continentId,
    this.categoryName,
    this.continentName,
    this.region,
    required this.country,
    this.salary,
    this.ageRange,
    this.summary,
    this.logoUrl,
    required this.postedDate,
    required this.expirationDate,
  });

  /// ✅ Safe parsing factory
  factory WorkAbroadJobModel.fromJson(Map<String, dynamic> json) {
    return WorkAbroadJobModel(
      id: _toInt(json['id']),
      title: json['title'] ?? '',
      companyName: json['company_name'] ?? '',
      categoryId: _toInt(json['category_id']),
      continentId: _toInt(json['continent_id']),

      /// ✅ Safe access to nested objects
      categoryName: json['category'] != null ? json['category']['name'] : null,
      continentName: json['continent'] != null ? json['continent']['name'] : null,

      region: json['region'],
      country: json['country'] ?? '',
      salary: json['salary'],
      ageRange: json['age_range'],
      summary: json['summary'],
      logoUrl: json['logo_url'],

      /// ✅ Safe parsing of dates
      postedDate: DateTime.tryParse(json['posted_date'] ?? '') ?? DateTime.now(),
      expirationDate: DateTime.tryParse(json['expiration_date'] ?? '') ?? DateTime.now(),
    );
  }

  /// 🔧 Helper to safely parse int fields (handles both int & string)
  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  toJson() {}
}
