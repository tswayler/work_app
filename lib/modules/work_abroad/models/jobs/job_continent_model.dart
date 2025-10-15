// lib/modules/work_abroad/models/job_continent_model.dart
class JobContinentModel {
  final int id;
  final String name;
  final int? jobsCount;

  const JobContinentModel({
    required this.id,
    required this.name,
    this.jobsCount,
  });

  factory JobContinentModel.fromJson(Map<String, dynamic> json) {
    return JobContinentModel(
      id: (json['id'] is int) ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      jobsCount: (json['jobs_count'] is int)
          ? json['jobs_count']
          : int.tryParse('${json['jobs_count'] ?? ''}'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (jobsCount != null) 'jobs_count': jobsCount,
  };
}
