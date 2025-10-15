class JobSeekerExtras {
  final String? ghanaCard;
  final String? dateOfBirth;        // "YYYY-MM-DD"
  final String? residentialAddress;
  final int? regionId;
  final int? districtId;
  final String? height;             // keep as string for now
  final String? weight;             // keep as string for now
  final String? phoneNumberAlt;
  final String? englishProficiency;
  final String? yearsOfWorkExperience;
  final String? skillArea;
  final String? otherSkillArea;
  final String? courseOfStudy;
  final String? levelOfEducation;
  final String? driverLicenseQuestion;
  final String? driverLicenseClass;
  final String? passportQuestion;
  final String? passportNo;
  final String? passportExpDate;    // "YYYY-MM-DD"
  final String? pliQuestion;
  final String? pliQuestionExplanation;

  final String? ghanaCardFrontFilename;
  final String? ghanaCardBackFilename;
  final String? cvFilename;

  final String? regionName;
  final String? districtName;

  const JobSeekerExtras({
    this.ghanaCard,
    this.dateOfBirth,
    this.residentialAddress,
    this.regionId,
    this.districtId,
    this.height,
    this.weight,
    this.phoneNumberAlt,
    this.englishProficiency,
    this.yearsOfWorkExperience,
    this.skillArea,
    this.otherSkillArea,
    this.courseOfStudy,
    this.levelOfEducation,
    this.driverLicenseQuestion,
    this.driverLicenseClass,
    this.passportQuestion,
    this.passportNo,
    this.passportExpDate,
    this.pliQuestion,
    this.pliQuestionExplanation,
    this.ghanaCardFrontFilename,
    this.ghanaCardBackFilename,
    this.cvFilename,
    this.regionName,
    this.districtName,
  });

  factory JobSeekerExtras.fromJson(Map<String, dynamic> j) => JobSeekerExtras(
    ghanaCard: j['ghana_card'],
    dateOfBirth: j['date_of_birth'],
    residentialAddress: j['residential_address'],
    regionId: j['region_id'] is int ? j['region_id'] : int.tryParse('${j['region_id'] ?? ''}'),
    districtId: j['district_id'] is int ? j['district_id'] : int.tryParse('${j['district_id'] ?? ''}'),
    height: j['height']?.toString(),
    weight: j['weight']?.toString(),
    phoneNumberAlt: j['phone_number_alt'],
    englishProficiency: j['english_proficiency'],
    yearsOfWorkExperience: j['years_of_work_experience'],
    skillArea: j['skill_area'],
    otherSkillArea: j['other_skill_area'],
    courseOfStudy: j['course_of_study'],
    levelOfEducation: j['level_of_education'],
    driverLicenseQuestion: j['driver_license_question'],
    driverLicenseClass: j['driver_license_class'],
    passportQuestion: j['passport_question'],
    passportNo: j['passport_no'] ?? j['passport_number'],
    passportExpDate: j['passport_exp_date'] ?? j['passport_expiry'],
    pliQuestion: j['pli_quetion'] ?? j['pli_question'],
    pliQuestionExplanation: j['pli_quetion_explanation'] ?? j['pli_question_explanation'],
    ghanaCardFrontFilename: j['ghana_card_front_filename'],
    ghanaCardBackFilename: j['ghana_card_back_filename'],
    cvFilename: j['cv_filename'],
    regionName: j['region_name'],
    districtName: j['district_name'],
  );
}
