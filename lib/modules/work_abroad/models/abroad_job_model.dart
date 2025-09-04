// lib/modules/work_abroad/models/work_abroad_job_model.dart

class WorkAbroadJobModel {
  final int id;
  final String title;
  final String companyName;
  final int categoryId;
  final int continentId;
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

  factory WorkAbroadJobModel.fromJson(Map<String, dynamic> json) {
    return WorkAbroadJobModel(
      id: json['id'],
      title: json['title'],
      companyName: json['company_name'],
      categoryId: json['category_id'],
      continentId: json['continent_id'],
      categoryName: json['category_name'],
      continentName: json['continent_name'],
      region: json['region'],
      country: json['country'],
      salary: json['salary'],
      ageRange: json['age_range'],
      summary: json['summary'],
      logoUrl: json['logo_url'],
      postedDate: DateTime.parse(json['posted_date']),
      expirationDate: DateTime.parse(json['expiration_date']),
    );
  }

  /// ✅ Added this
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'company_name': companyName,
      'category_id': categoryId,
      'continent_id': continentId,
      'category_name': categoryName,
      'continent_name': continentName,
      'region': region,
      'country': country,
      'salary': salary,
      'age_range': ageRange,
      'summary': summary,
      'logo_url': logoUrl,
      'posted_date': postedDate.toIso8601String(),
      'expiration_date': expirationDate.toIso8601String(),
    };
  }
}
