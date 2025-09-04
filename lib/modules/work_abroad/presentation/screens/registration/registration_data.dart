class RegistrationData {
  // Step 1
  final String? firstName;
  final String? lastName;
  final String? middleName;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? height;
  final String? weight;
  final String? nationality;
  final String? region;
  final String? district;
  final String? idNumber;
  final String? email;        // ✅ NEW: separate email
  final String? phone;        // ✅ NEW: separate phone
  final String? altPhone;
  final String? residentialAddress;
  final String? frontCardPath;
  final String? backCardPath;
  final String? nokFullName;
  final String? nokRelationship;
  final String? nokContact;

  // Step 2
  final String? educationLevel;
  final String? courseArea;
  final String? skillArea;
  final String? workExperienceYears;
  final bool? hasLicense;
  final String? licenseClass;
  final String? englishProficiency;
  final String? frenchProficiency;
  final String? arabicProficiency;
  final String? otherLanguageProficiency;
  final bool? hasPassport;
  final String? passportNumber;
  final DateTime? passportExpiry;
  final String? preferredDestinations;

  // Step 3
  final String? cvFilePath;
  final bool? hasCriminalRecord;
  final String? criminalRecordExplanation;
  final bool? agreedDeclaration;
  final bool? agreedConsent;
  final String? registrationCode;

  const RegistrationData({
    this.firstName,
    this.lastName,
    this.middleName,
    this.dateOfBirth,
    this.gender,
    this.height,
    this.weight,
    this.nationality,
    this.region,
    this.district,
    this.idNumber,
    this.email,
    this.phone,
    this.altPhone,
    this.residentialAddress,
    this.frontCardPath,
    this.backCardPath,
    this.nokFullName,
    this.nokRelationship,
    this.nokContact,
    this.educationLevel,
    this.courseArea,
    this.skillArea,
    this.workExperienceYears,
    this.hasLicense,
    this.licenseClass,
    this.englishProficiency,
    this.frenchProficiency,
    this.arabicProficiency,
    this.otherLanguageProficiency,
    this.hasPassport,
    this.passportNumber,
    this.passportExpiry,
    this.preferredDestinations,
    this.cvFilePath,
    this.hasCriminalRecord,
    this.criminalRecordExplanation,
    this.agreedDeclaration,
    this.agreedConsent,
    this.registrationCode,
  });

  // 🔄 CopyWith for updates
  RegistrationData copyWith({
    String? firstName,
    String? lastName,
    String? middleName,
    DateTime? dateOfBirth,
    String? gender,
    String? height,
    String? weight,
    String? nationality,
    String? region,
    String? district,
    String? idNumber,
    String? email,
    String? phone,
    String? altPhone,
    String? residentialAddress,
    String? frontCardPath,
    String? backCardPath,
    String? nokFullName,
    String? nokRelationship,
    String? nokContact,
    String? educationLevel,
    String? courseArea,
    String? skillArea,
    String? workExperienceYears,
    bool? hasLicense,
    String? licenseClass,
    String? englishProficiency,
    String? frenchProficiency,
    String? arabicProficiency,
    String? otherLanguageProficiency,
    bool? hasPassport,
    String? passportNumber,
    DateTime? passportExpiry,
    String? preferredDestinations,
    String? cvFilePath,
    bool? hasCriminalRecord,
    String? criminalRecordExplanation,
    bool? agreedDeclaration,
    bool? agreedConsent,
    String? registrationCode,
  }) {
    return RegistrationData(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      middleName: middleName ?? this.middleName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      nationality: nationality ?? this.nationality,
      region: region ?? this.region,
      district: district ?? this.district,
      idNumber: idNumber ?? this.idNumber,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      altPhone: altPhone ?? this.altPhone,
      residentialAddress: residentialAddress ?? this.residentialAddress,
      frontCardPath: frontCardPath ?? this.frontCardPath,
      backCardPath: backCardPath ?? this.backCardPath,
      nokFullName: nokFullName ?? this.nokFullName,
      nokRelationship: nokRelationship ?? this.nokRelationship,
      nokContact: nokContact ?? this.nokContact,
      educationLevel: educationLevel ?? this.educationLevel,
      courseArea: courseArea ?? this.courseArea,
      skillArea: skillArea ?? this.skillArea,
      workExperienceYears: workExperienceYears ?? this.workExperienceYears,
      hasLicense: hasLicense ?? this.hasLicense,
      licenseClass: licenseClass ?? this.licenseClass,
      englishProficiency: englishProficiency ?? this.englishProficiency,
      frenchProficiency: frenchProficiency ?? this.frenchProficiency,
      arabicProficiency: arabicProficiency ?? this.arabicProficiency,
      otherLanguageProficiency: otherLanguageProficiency ?? this.otherLanguageProficiency,
      hasPassport: hasPassport ?? this.hasPassport,
      passportNumber: passportNumber ?? this.passportNumber,
      passportExpiry: passportExpiry ?? this.passportExpiry,
      preferredDestinations: preferredDestinations ?? this.preferredDestinations,
      cvFilePath: cvFilePath ?? this.cvFilePath,
      hasCriminalRecord: hasCriminalRecord ?? this.hasCriminalRecord,
      criminalRecordExplanation: criminalRecordExplanation ?? this.criminalRecordExplanation,
      agreedDeclaration: agreedDeclaration ?? this.agreedDeclaration,
      agreedConsent: agreedConsent ?? this.agreedConsent,
      registrationCode: registrationCode ?? this.registrationCode,
    );
  }

  // ✅ Local persistence mapping
  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'middleName': middleName,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'height': height,
      'weight': weight,
      'nationality': nationality,
      'region': region,
      'district': district,
      'idNumber': idNumber,
      'email': email,
      'phone': phone,
      'altPhone': altPhone,
      'residentialAddress': residentialAddress,
      'frontCardPath': frontCardPath,
      'backCardPath': backCardPath,
      'nokFullName': nokFullName,
      'nokRelationship': nokRelationship,
      'nokContact': nokContact,
      'educationLevel': educationLevel,
      'courseArea': courseArea,
      'skillArea': skillArea,
      'workExperienceYears': workExperienceYears,
      'hasLicense': hasLicense,
      'licenseClass': licenseClass,
      'englishProficiency': englishProficiency,
      'frenchProficiency': frenchProficiency,
      'arabicProficiency': arabicProficiency,
      'otherLanguageProficiency': otherLanguageProficiency,
      'hasPassport': hasPassport,
      'passportNumber': passportNumber,
      'passportExpiry': passportExpiry?.toIso8601String(),
      'preferredDestinations': preferredDestinations,
      'cvFilePath': cvFilePath,
      'hasCriminalRecord': hasCriminalRecord,
      'criminalRecordExplanation': criminalRecordExplanation,
      'agreedDeclaration': agreedDeclaration,
      'agreedConsent': agreedConsent,
      'registrationCode': registrationCode,
    };
  }

  // ✅ From map (SharedPreferences)
  factory RegistrationData.fromMap(Map<String, dynamic> map) {
    return RegistrationData(
      firstName: map['firstName'],
      lastName: map['lastName'],
      middleName: map['middleName'],
      dateOfBirth: map['dateOfBirth'] != null ? DateTime.tryParse(map['dateOfBirth']) : null,
      gender: map['gender'],
      height: map['height'],
      weight: map['weight'],
      nationality: map['nationality'],
      region: map['region'],
      district: map['district'],
      idNumber: map['idNumber'],
      email: map['email'],
      phone: map['phone'],
      altPhone: map['altPhone'],
      residentialAddress: map['residentialAddress'],
      frontCardPath: map['frontCardPath'],
      backCardPath: map['backCardPath'],
      nokFullName: map['nokFullName'],
      nokRelationship: map['nokRelationship'],
      nokContact: map['nokContact'],
      educationLevel: map['educationLevel'],
      courseArea: map['courseArea'],
      skillArea: map['skillArea'],
      workExperienceYears: map['workExperienceYears'],
      hasLicense: map['hasLicense'],
      licenseClass: map['licenseClass'],
      englishProficiency: map['englishProficiency'],
      frenchProficiency: map['frenchProficiency'],
      arabicProficiency: map['arabicProficiency'],
      otherLanguageProficiency: map['otherLanguageProficiency'],
      hasPassport: map['hasPassport'],
      passportNumber: map['passportNumber'],
      passportExpiry: map['passportExpiry'] != null ? DateTime.tryParse(map['passportExpiry']) : null,
      preferredDestinations: map['preferredDestinations'],
      cvFilePath: map['cvFilePath'],
      hasCriminalRecord: map['hasCriminalRecord'],
      criminalRecordExplanation: map['criminalRecordExplanation'],
      agreedDeclaration: map['agreedDeclaration'],
      agreedConsent: map['agreedConsent'],
      registrationCode: map['registrationCode'],
    );
  }

  /// ✅ JSON for API submission
  Map<String, dynamic> toApiJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'middle_name': middleName,
      'dob': dateOfBirth != null
          ? "${dateOfBirth!.year}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}"
          : null,
      'gender': gender,
      'height': height,
      'weight': weight,
      'nationality': nationality,
      'region': region,
      'district': district,
      'ghana_card_number': idNumber,
      'email': email,         // ✅ now sends real email
      'phone': phone,         // ✅ now sends real phone
      'alt_phone': altPhone,
      'residential_address': residentialAddress,
      'nok_name': nokFullName,
      'nok_relationship': nokRelationship,
      'nok_contact': nokContact,
      'education_level': educationLevel,
      'course_area': courseArea,
      'skill_area': skillArea,
      'experience_years': workExperienceYears,
      'has_license': hasLicense == true ? '1' : '0',
      'license_class': licenseClass,
      'english_proficiency': englishProficiency,
      'french_proficiency': frenchProficiency,
      'arabic_proficiency': arabicProficiency,
      'other_language_proficiency': otherLanguageProficiency,
      'has_passport': hasPassport == true ? '1' : '0',
      'passport_number': passportNumber,
      'passport_expiry': passportExpiry != null
          ? "${passportExpiry!.year}-${passportExpiry!.month.toString().padLeft(2, '0')}-${passportExpiry!.day.toString().padLeft(2, '0')}"
          : null,
      'preferred_destinations': preferredDestinations,
      'has_criminal_record': hasCriminalRecord == true ? '1' : '0',
      'criminal_record_explanation': criminalRecordExplanation,
      'agreed_declaration': agreedDeclaration == true ? '1' : '0',
      'agreed_consent': agreedConsent == true ? '1' : '0',
      'registration_code': registrationCode,
    };
  }
}
