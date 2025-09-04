class JobApplication {
  final String id;
  final String title;
  final String company;
  final String status;
  final DateTime appliedDate;
  final String location;
  final double salary;
  final List<String> highlights;
  final String? cvTitle;

  JobApplication({
    required this.id,
    required this.title,
    required this.company,
    required this.status,
    required this.appliedDate,
    required this.location,
    required this.salary,
    required this.highlights,
    this.cvTitle,
  });

  factory JobApplication.fromJson(Map<String, dynamic> map) {
    print("🔥 Raw Application JSON: $map");
    print("📦 Job inside application: ${map['job']}");

    final job = map['job'] ?? {};

    return JobApplication(
      id: map['id']?.toString() ?? '',
      title: job['title'] ?? '',
      company: job['company_name'] ?? '',
      status: map['status'] ?? 'Applied',
      appliedDate: DateTime.tryParse(map['applied_date'] ?? '') ?? DateTime.now(),
      location: job['location'] ?? '',
      salary: double.tryParse(job['salary']?.toString() ?? '0') ?? 0.0,
      highlights: List<String>.from(job['highlights'] ?? []),
      cvTitle: map['cv_title'],
    );
  }
}
