class JobContinentModel {
  final int id;
  final String name;
  final int? jobsCount;

  JobContinentModel({
    required this.id,
    required this.name,
    this.jobsCount,
  });

  factory JobContinentModel.fromJson(Map<String, dynamic> json) {
    return JobContinentModel(
      id: json['id'],
      name: json['name'],
      jobsCount: json['jobs_count'], // ensure API returns this
    );
  }
}
