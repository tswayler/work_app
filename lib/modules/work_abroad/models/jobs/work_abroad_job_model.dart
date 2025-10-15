class WorkAbroadJobModel {
  final int id;
  final String jobCode;
  final String name;
  final String? postType;
  final String? specifiedGenders;
  final String? description;
  final int? categoryId;
  final int? continentId;
  final int? countryId;
  final int? minAge;
  final int? maxAge;
  final int? noOfBeneficiaries;
  final String? employmentDuration;
  final String? medicalRequirement;
  final String? financialRequirement;
  final String? minQualification;
  final String? maxQualification;
  final String? minHeight;
  final String? maxHeight;
  final String? minWeight;
  final String? maxWeight;
  final String? startDate;
  final String? endDate;
  final int? userId;
  final int? isActive;
  final String? approvedAt;
  final int? approvedBy;
  final String? createdAt;
  final String? updatedAt;

  // ✅ Nested relationships
  final JobNestedModel? category;
  final JobNestedModel? country;
  final JobNestedModel? continent;

  const WorkAbroadJobModel({
    required this.id,
    required this.jobCode,
    required this.name,
    this.postType,
    this.specifiedGenders,
    this.description,
    this.categoryId,
    this.continentId,
    this.countryId,
    this.minAge,
    this.maxAge,
    this.noOfBeneficiaries,
    this.employmentDuration,
    this.medicalRequirement,
    this.financialRequirement,
    this.minQualification,
    this.maxQualification,
    this.minHeight,
    this.maxHeight,
    this.minWeight,
    this.maxWeight,
    this.startDate,
    this.endDate,
    this.userId,
    this.isActive,
    this.approvedAt,
    this.approvedBy,
    this.createdAt,
    this.updatedAt,
    this.category,
    this.country,
    this.continent,
  });

  factory WorkAbroadJobModel.fromJson(Map<String, dynamic> json) {
    return WorkAbroadJobModel(
      id: json['id'] ?? 0,
      jobCode: json['job_code'] ?? '',
      name: json['name'] ?? '',
      postType: json['post_type'],
      specifiedGenders: json['specified_genders'],
      description: json['description'],
      categoryId: json['category_id'],
      continentId: json['continent_id'],
      countryId: json['country_id'],
      minAge: json['min_age'],
      maxAge: json['max_age'],
      noOfBeneficiaries: json['no_of_beneficiaries'],
      employmentDuration: json['employment_duration'],
      medicalRequirement: json['medical_requirement'],
      financialRequirement: json['financial_requirement'],
      minQualification: json['min_qualification'],
      maxQualification: json['max_qualification'],
      minHeight: json['min_height'],
      maxHeight: json['max_height'],
      minWeight: json['min_weight'],
      maxWeight: json['max_weight'],
      startDate: json['start_date'],
      endDate: json['end_date'],
      userId: json['user_id'],
      isActive: json['is_active'],
      approvedAt: json['approved_at'],
      approvedBy: json['approved_by'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      category: json['category'] != null
          ? JobNestedModel.fromJson(json['category'])
          : null,
      country: json['country'] != null
          ? JobNestedModel.fromJson(json['country'])
          : null,
      continent: json['continent'] != null
          ? JobNestedModel.fromJson(json['continent'])
          : null,
    );
  }

  /// ✅ Add this
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'job_code': jobCode,
      'name': name,
      'post_type': postType,
      'specified_genders': specifiedGenders,
      'description': description,
      'category_id': categoryId,
      'continent_id': continentId,
      'country_id': countryId,
      'min_age': minAge,
      'max_age': maxAge,
      'no_of_beneficiaries': noOfBeneficiaries,
      'employment_duration': employmentDuration,
      'medical_requirement': medicalRequirement,
      'financial_requirement': financialRequirement,
      'min_qualification': minQualification,
      'max_qualification': maxQualification,
      'min_height': minHeight,
      'max_height': maxHeight,
      'min_weight': minWeight,
      'max_weight': maxWeight,
      'start_date': startDate,
      'end_date': endDate,
      'user_id': userId,
      'is_active': isActive,
      'approved_at': approvedAt,
      'approved_by': approvedBy,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'category': category?.toJson(),
      'country': country?.toJson(),
      'continent': continent?.toJson(),
    };
  }
}

class JobNestedModel {
  final int id;
  final String name;

  const JobNestedModel({
    required this.id,
    required this.name,
  });

  factory JobNestedModel.fromJson(Map<String, dynamic> json) {
    return JobNestedModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  /// ✅ Add this
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };
}
