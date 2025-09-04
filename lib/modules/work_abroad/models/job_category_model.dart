class JobCategoryModel {
  final int id;
  final String name;
  final String? description;
  final int? jobsCount; // ✅ match Laravel's "jobs_count"

  JobCategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.jobsCount,
  });

  factory JobCategoryModel.fromJson(Map<String, dynamic> json) {
    return JobCategoryModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      jobsCount: json['jobs_count'], // ✅ correct key name from Laravel
    );
  }
}
