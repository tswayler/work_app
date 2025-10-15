import 'package:intl/intl.dart';

class RegistrationData {
  // ────────────────────────────────
  // Step 1 – Personal Info
  // ────────────────────────────────
  final String? firstName;
  final String? lastName;
  final String? middleName;
  final DateTime? dateOfBirth;
  final String? gender;
  /// Stored as text; if you store cm in UI, we convert to meters for API.
  final String? height;
  final String? weight;
  final String? nationality;
  /// Display names (for UI)
  final String? region;
  final String? district;
  /// IDs expected by backend
  final int? regionId;
  final int? districtId;
  final String? ghanaCard;
  final String? email;
  final String? phone;
  final String? altPhone;
  final String? residentialAddress;
  final String? frontCardPath; // Ghana Card Front upload (local path)
  final String? backCardPath;  // Ghana Card Back upload (local path)
  final String? nokFullName;
  final String? nokRelationship;
  final String? nokContact;

  // ────────────────────────────────
  // Step 2 – Job & Education Info
  // ────────────────────────────────
  final String? educationLevel;
  final String? courseArea;
  final String? skillArea;
  final String? otherSkillArea;
  final String? workExperienceYears;
  final bool? hasLicense;
  final String? licenseClass;

  /// ✅ CSV string like: "English, French, Twi"
  /// (UI saves CSV; we convert to array for API in toApiJson)
  final String? languageProficiency;

  /// Optional free text when “Other” is ticked.
  final String? otherLanguageProficiency;

  /// ✅ Required in UI: Basic/Intermediate/Advanced/Fluent
  final String? englishProficiency;

  /// (Kept for backward-compat if referenced elsewhere; not required)
  final String? frenchProficiency;
  final String? arabicProficiency;

  final bool? hasPassport;
  final String? passportNumber;
  final DateTime? passportExpiry;

  /// ✅ CSV string from UI; converted to array for API in toApiJson.
  final String? preferredDestinations;

  // ────────────────────────────────
  // Step 3 – Attachments & Declarations
  // ────────────────────────────────
  final String? cvFilePath;
  final bool? hasCriminalRecord;
  final String? criminalRecordExplanation;
  final bool? agreedDeclaration;
  final bool? agreedConsent;
  final String? registrationCode;

  const RegistrationData({
    // Step 1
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
    this.regionId,
    this.districtId,
    this.ghanaCard,
    this.email,
    this.phone,
    this.altPhone,
    this.residentialAddress,
    this.frontCardPath,
    this.backCardPath,
    this.nokFullName,
    this.nokRelationship,
    this.nokContact,
    // Step 2
    this.educationLevel,
    this.courseArea,
    this.skillArea,
    this.otherSkillArea,
    this.workExperienceYears,
    this.hasLicense,
    this.licenseClass,
    this.languageProficiency,          // <- CSV
    this.otherLanguageProficiency,
    this.englishProficiency,
    this.frenchProficiency,
    this.arabicProficiency,
    this.hasPassport,
    this.passportNumber,
    this.passportExpiry,
    this.preferredDestinations,        // <- CSV
    // Step 3
    this.cvFilePath,
    this.hasCriminalRecord,
    this.criminalRecordExplanation,
    this.agreedDeclaration,
    this.agreedConsent,
    this.registrationCode,
  });

  // ────────────────────────────────
  // CopyWith for Riverpod Updates
  // ────────────────────────────────
  RegistrationData copyWith({
    // Step 1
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
    int? regionId,
    int? districtId,
    String? ghanaCard,
    String? email,
    String? phone,
    String? altPhone,
    String? residentialAddress,
    String? frontCardPath,
    String? backCardPath,
    String? nokFullName,
    String? nokRelationship,
    String? nokContact,
    // Step 2
    String? educationLevel,
    String? courseArea,
    String? skillArea,
    String? otherSkillArea,
    String? workExperienceYears,
    bool? hasLicense,
    String? licenseClass,
    String? languageProficiency,          // <- CSV
    String? otherLanguageProficiency,
    String? englishProficiency,
    String? frenchProficiency,
    String? arabicProficiency,
    bool? hasPassport,
    String? passportNumber,
    DateTime? passportExpiry,
    String? preferredDestinations,        // <- CSV
    // Step 3
    String? cvFilePath,
    bool? hasCriminalRecord,
    String? criminalRecordExplanation,
    bool? agreedDeclaration,
    bool? agreedConsent,
    String? registrationCode,
  }) {
    return RegistrationData(
      // Step 1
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
      regionId: regionId ?? this.regionId,
      districtId: districtId ?? this.districtId,
      ghanaCard: ghanaCard ?? this.ghanaCard,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      altPhone: altPhone ?? this.altPhone,
      residentialAddress: residentialAddress ?? this.residentialAddress,
      frontCardPath: frontCardPath ?? this.frontCardPath,
      backCardPath: backCardPath ?? this.backCardPath,
      nokFullName: nokFullName ?? this.nokFullName,
      nokRelationship: nokRelationship ?? this.nokRelationship,
      nokContact: nokContact ?? this.nokContact,
      // Step 2
      educationLevel: educationLevel ?? this.educationLevel,
      courseArea: courseArea ?? this.courseArea,
      skillArea: skillArea ?? this.skillArea,
      otherSkillArea: otherSkillArea ?? this.otherSkillArea,
      workExperienceYears: workExperienceYears ?? this.workExperienceYears,
      hasLicense: hasLicense ?? this.hasLicense,
      licenseClass: licenseClass ?? this.licenseClass,
      languageProficiency: languageProficiency ?? this.languageProficiency, // CSV
      otherLanguageProficiency:
      otherLanguageProficiency ?? this.otherLanguageProficiency,
      englishProficiency: englishProficiency ?? this.englishProficiency,
      frenchProficiency: frenchProficiency ?? this.frenchProficiency,
      arabicProficiency: arabicProficiency ?? this.arabicProficiency,
      hasPassport: hasPassport ?? this.hasPassport,
      passportNumber: passportNumber ?? this.passportNumber,
      passportExpiry: passportExpiry ?? this.passportExpiry,
      preferredDestinations:
      preferredDestinations ?? this.preferredDestinations, // CSV
      // Step 3
      cvFilePath: cvFilePath ?? this.cvFilePath,
      hasCriminalRecord: hasCriminalRecord ?? this.hasCriminalRecord,
      criminalRecordExplanation:
      criminalRecordExplanation ?? this.criminalRecordExplanation,
      agreedDeclaration: agreedDeclaration ?? this.agreedDeclaration,
      agreedConsent: agreedConsent ?? this.agreedConsent,
      registrationCode: registrationCode ?? this.registrationCode,
    );
  }

  // ────────────────────────────────
  // Convert to Laravel API JSON
  // ────────────────────────────────
  Map<String, dynamic> toApiJson() {
    // Backend expects Y-m-d
    String? formatDate(DateTime? d) =>
        d != null ? DateFormat('yyyy-MM-dd').format(d) : null;

    // CSV -> List<String>
    List<String> _csvToArray(String? csv) {
      final raw = (csv ?? '').trim();
      if (raw.isEmpty) return <String>[];
      return raw
          .split(RegExp(r'[;,]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    String? _heightMeters() {
      final cm = double.tryParse(height ?? '');
      if (cm == null) return height; // leave as-is if user typed meters text
      return (cm / 100.0).toStringAsFixed(2);
    }

    return {
      'first_name': firstName,
      'last_name': lastName,
      'other_name': middleName,
      'date_of_birth': formatDate(dateOfBirth),
      'gender': gender,
      'height': _heightMeters(),
      'weight': weight,
      'nationality': nationality,
      'region_id': regionId?.toString(),
      'district_id': districtId?.toString(),
      'ghana_card': ghanaCard,
      'email': email,
      'phone_number': phone,
      'phone_number_alt': altPhone,
      'residential_address': residentialAddress,
      'emerg_contact_person': nokFullName,
      'relation_ecp': nokRelationship,
      'emg_phone_number': nokContact,

      'level_of_education': educationLevel,
      'course_of_study': courseArea,
      'skill_area': skillArea,
      'other_skill_area': otherSkillArea,
      'years_of_work_experience': workExperienceYears,

      'driver_license_question': hasLicense == true ? 'Yes' : 'No',
      'driver_license_class': licenseClass,

      // ✅ Arrays for backend
      'language_proficiency': _csvToArray(languageProficiency),
      'other_language_proficiency': otherLanguageProficiency,
      'english_proficiency': englishProficiency,

      'passport_question': hasPassport == true ? 'Yes' : 'No',
      'passport_no': passportNumber,
      'passport_exp_date': formatDate(passportExpiry),

      'prefered_work_dest': _csvToArray(preferredDestinations),

      'pli_quetion': hasCriminalRecord == true ? 'Yes' : 'No',
      'pli_quetion_explanation': criminalRecordExplanation,
    };
  }

  // ────────────────────────────────
  // Local Persistence
  // ────────────────────────────────
  Map<String, dynamic> toMap() => {
    // Step 1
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
    'regionId': regionId,
    'districtId': districtId,
    'ghanaCard': ghanaCard,
    'email': email,
    'phone': phone,
    'altPhone': altPhone,
    'residentialAddress': residentialAddress,
    'frontCardPath': frontCardPath,
    'backCardPath': backCardPath,
    'nokFullName': nokFullName,
    'nokRelationship': nokRelationship,
    'nokContact': nokContact,
    // Step 2
    'educationLevel': educationLevel,
    'courseArea': courseArea,
    'skillArea': skillArea,
    'otherSkillArea': otherSkillArea,
    'workExperienceYears': workExperienceYears,
    'hasLicense': hasLicense,
    'licenseClass': licenseClass,
    'languageProficiency': languageProficiency,   // CSV
    'otherLanguageProficiency': otherLanguageProficiency,
    'englishProficiency': englishProficiency,
    'frenchProficiency': frenchProficiency,
    'arabicProficiency': arabicProficiency,
    'hasPassport': hasPassport,
    'passportNumber': passportNumber,
    'passportExpiry': passportExpiry?.toIso8601String(),
    'preferredDestinations': preferredDestinations, // CSV
    // Step 3
    'cvFilePath': cvFilePath,
    'hasCriminalRecord': hasCriminalRecord,
    'criminalRecordExplanation': criminalRecordExplanation,
    'agreedDeclaration': agreedDeclaration,
    'agreedConsent': agreedConsent,
    'registrationCode': registrationCode,
  };

  factory RegistrationData.fromMap(Map<String, dynamic> map) {
    return RegistrationData(
      // Step 1
      firstName: map['firstName'],
      lastName: map['lastName'],
      middleName: map['middleName'],
      dateOfBirth: map['dateOfBirth'] != null
          ? DateTime.tryParse(map['dateOfBirth'])
          : null,
      gender: map['gender'],
      height: map['height'],
      weight: map['weight'],
      nationality: map['nationality'],
      region: map['region'],
      district: map['district'],
      regionId: map['regionId'],
      districtId: map['districtId'],
      ghanaCard: map['ghanaCard'],
      email: map['email'],
      phone: map['phone'],
      altPhone: map['altPhone'],
      residentialAddress: map['residentialAddress'],
      frontCardPath: map['frontCardPath'],
      backCardPath: map['backCardPath'],
      nokFullName: map['nokFullName'],
      nokRelationship: map['nokRelationship'],
      nokContact: map['nokContact'],
      // Step 2
      educationLevel: map['educationLevel'],
      courseArea: map['courseArea'],
      skillArea: map['skillArea'],
      otherSkillArea: map['otherSkillArea'],
      workExperienceYears: map['workExperienceYears'],
      hasLicense: map['hasLicense'],
      licenseClass: map['licenseClass'],
      languageProficiency: map['languageProficiency'],     // CSV
      otherLanguageProficiency: map['otherLanguageProficiency'],
      englishProficiency: map['englishProficiency'],
      frenchProficiency: map['frenchProficiency'],
      arabicProficiency: map['arabicProficiency'],
      hasPassport: map['hasPassport'],
      passportNumber: map['passportNumber'],
      passportExpiry: map['passportExpiry'] != null
          ? DateTime.tryParse(map['passportExpiry'])
          : null,
      preferredDestinations: map['preferredDestinations'], // CSV
      // Step 3
      cvFilePath: map['cvFilePath'],
      hasCriminalRecord: map['hasCriminalRecord'],
      criminalRecordExplanation: map['criminalRecordExplanation'],
      agreedDeclaration: map['agreedDeclaration'],
      agreedConsent: map['agreedConsent'],
      registrationCode: map['registrationCode'],
    );
  }
}
