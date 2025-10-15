class JobCategoryModel {
  final int id;
  final String name;
  final int? jobsCount;

  const JobCategoryModel({
    required this.id,
    required this.name,
    this.jobsCount,
  });

  JobCategoryModel copyWith({
    int? id,
    String? name,
    int? jobsCount,
  }) {
    return JobCategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      jobsCount: jobsCount ?? this.jobsCount,
    );
  }

  factory JobCategoryModel.fromJson(Map<String, dynamic> json) {
    return JobCategoryModel(
      id: (json['id'] is int)
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      jobsCount: (json['jobs_count'] is int)
          ? json['jobs_count']
          : int.tryParse(json['jobs_count']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (jobsCount != null) 'jobs_count': jobsCount,
  };
}
