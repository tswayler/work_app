import 'dart:convert';

class Job {
  final String id;
  final String title;
  final String companyName;
  final String companyLogo;
  final String location;
  final double salary;
  final String type;
  final List<String> highlights;
  final String jobDescription;
  final List<String> benefits;
  final List<String> requirements;
  final DateTime datePosted;
  final DateTime expirationDate;
  final List<String> requiredSkills;
  final String category;

  Job({
    required this.id,
    required this.title,
    required this.companyName,
    required this.companyLogo,
    required this.location,
    required this.salary,
    required this.type,
    required this.highlights,
    required this.jobDescription,
    required this.benefits,
    required this.requirements,
    required this.datePosted,
    required this.expirationDate,
    required this.requiredSkills,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'company_name': companyName,
      'company_logo': companyLogo,
      'location': location,
      'salary': salary,
      'type': type,
      'highlights': highlights,
      'job_description': jobDescription,
      'benefits': benefits,
      'requirements': requirements,
      'date_posted': datePosted.toIso8601String(),
      'expiration_date': expirationDate.toIso8601String(),
      'required_skills': requiredSkills,
      'category': category,
    };
  }

  factory Job.fromMap(Map<String, dynamic> map) {
    return Job(
      id: map['id'].toString(),
      title: map['title'] ?? '',
      companyName: map['company_name'] ?? '',
      companyLogo: map['company_logo'] ?? '',
      location: map['location'] ?? '',
      salary: (map['salary'] is String)
          ? double.tryParse(map['salary'].toString().replaceAll(',', '')) ?? 0.0
          : map['salary'].toDouble(),
      type: map['type'] ?? 'Full Time',
      highlights: List<String>.from(map['highlights'] ?? []),
      jobDescription: map['job_description'] ?? '',
      benefits: List<String>.from(map['benefits'] ?? []),
      requirements: List<String>.from(map['requirements'] ?? []),
      datePosted: DateTime.parse(map['date_posted']),
      expirationDate: DateTime.parse(map['expiration_date']),
      requiredSkills: List<String>.from(map['required_skills'] ?? []),
      category: map['category'] ?? 'Unknown',
    );
  }

  String toJson() => json.encode(toMap());

  factory Job.fromJson(String source) => Job.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Job && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  Job copyWith({
    String? id,
    String? title,
    String? companyName,
    String? companyLogo,
    String? location,
    double? salary,
    String? type,
    List<String>? highlights,
    String? jobDescription,
    List<String>? benefits,
    List<String>? requirements,
    DateTime? datePosted,
    DateTime? expirationDate,
    List<String>? requiredSkills,
    String? category,
  }) {
    return Job(
      id: id ?? this.id,
      title: title ?? this.title,
      companyName: companyName ?? this.companyName,
      companyLogo: companyLogo ?? this.companyLogo,
      location: location ?? this.location,
      salary: salary ?? this.salary,
      type: type ?? this.type,
      highlights: highlights ?? this.highlights,
      jobDescription: jobDescription ?? this.jobDescription,
      benefits: benefits ?? this.benefits,
      requirements: requirements ?? this.requirements,
      datePosted: datePosted ?? this.datePosted,
      expirationDate: expirationDate ?? this.expirationDate,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      category: category ?? this.category,
    );
  }
}
