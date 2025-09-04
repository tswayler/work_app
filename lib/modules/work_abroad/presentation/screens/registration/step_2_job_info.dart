// step_2_job_info_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:work_app/modules/work_abroad/presentation/screens/registration/registration_data.dart';
import 'registration_controller.dart';

class Step2JobInfoScreen extends ConsumerStatefulWidget {
  const Step2JobInfoScreen({super.key});

  @override
  ConsumerState<Step2JobInfoScreen> createState() => _Step2JobInfoScreenState();
}

class _Step2JobInfoScreenState extends ConsumerState<Step2JobInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _courseController = TextEditingController();
  final _passportNumberController = TextEditingController();
  final _passportExpiryController = TextEditingController();
  final _workDestinationsController = TextEditingController();

  // State
  String? _selectedEducationLevel;
  String? _selectedSkillArea;
  String? _selectedExperienceYears;
  String? _selectedLicenseClass;
  bool _hasLicense = false;
  bool _hasPassport = false;
  DateTime? _selectedPassportExpiry;

  String? _englishProficiency;
  String? _frenchProficiency;
  String? _arabicProficiency;
  String? _otherLanguageProficiency;

  // Dropdown data
  final _proficiencyLevels = ["None", "Basic", "Intermediate", "Advanced", "Fluent"];
  final _educationLevels = [
    'BECE', 'WASCE/SSCE', 'HND', 'Degree', 'Masters',
    'NVTI Proficiency I', 'NVTI Proficiency II', 'NVTI Proficiency III',
    'NVTI Foundation Certificate', 'NVTI Certificate I', 'NVTI Certificate II',
    'PhD', 'None', 'Other'
  ];
  final _skillAreas = [
    'Healthcare (Nursing, Caregiving, etc.)',
    'Construction (Masonry, Carpentry, Welding, etc.)',
    'Agriculture & Farming',
    'Hospitality (Hotel Services, Catering, etc.)',
    'Driving', 'Other'
  ];
  final _experienceYearsOptions = [
    'Less than 1 year', '1-2 years', '3-5 years', '5-10 years'
  ];
  final _licenseClasses = ['A', 'B', 'C', 'D', 'E', 'F'];

  @override
  void initState() {
    super.initState();
    final data = ref.read(registrationControllerProvider);
    _populateFields(data);
  }

  void _populateFields(RegistrationData data) {
    _selectedEducationLevel = data.educationLevel;
    _courseController.text = data.courseArea ?? '';
    _selectedSkillArea = data.skillArea;
    _selectedExperienceYears = data.workExperienceYears;
    _hasLicense = data.hasLicense ?? false;
    _selectedLicenseClass = data.licenseClass;
    _englishProficiency = data.englishProficiency;
    _frenchProficiency = data.frenchProficiency;
    _arabicProficiency = data.arabicProficiency;
    _otherLanguageProficiency = data.otherLanguageProficiency;
    _hasPassport = data.hasPassport ?? false;
    _passportNumberController.text = data.passportNumber ?? '';
    _passportExpiryController.text = data.passportExpiry != null
        ? "${data.passportExpiry!.year}-${data.passportExpiry!.month.toString().padLeft(2, '0')}-${data.passportExpiry!.day.toString().padLeft(2, '0')}"
        : '';
    _workDestinationsController.text = data.preferredDestinations ?? '';
  }

  void _updateData() {
    final notifier = ref.read(registrationControllerProvider.notifier);
    final current = ref.read(registrationControllerProvider);
    notifier.update(current.copyWith(
      educationLevel: _selectedEducationLevel,
      courseArea: _courseController.text,
      skillArea: _selectedSkillArea,
      workExperienceYears: _selectedExperienceYears,
      hasLicense: _hasLicense,
      licenseClass: _selectedLicenseClass,
      englishProficiency: _englishProficiency,
      frenchProficiency: _frenchProficiency,
      arabicProficiency: _arabicProficiency,
      otherLanguageProficiency: _otherLanguageProficiency,
      hasPassport: _hasPassport,
      passportNumber: _passportNumberController.text,
      passportExpiry: _selectedPassportExpiry,
      preferredDestinations: _workDestinationsController.text,
    ));
  }

  InputDecoration _inputDecoration(String label) {
    final theme = Theme.of(context);
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: theme.colorScheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: theme.dividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
      ),
    );
  }

  Widget _buildDropdown(String label, String? value, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: _inputDecoration(label),
      value: value,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (val) {
        onChanged(val);
        _updateData();
      },
      validator: (v) => v == null ? 'Required' : null,
    );
  }

  void _handleNext() {
    if (_formKey.currentState!.validate()) {
      _updateData();
      context.push('/register/personal-info');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Step 2: Job Information"),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text('Educational Background', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              _buildDropdown('Educational Level', _selectedEducationLevel, _educationLevels, (val) => setState(() => _selectedEducationLevel = val)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _courseController,
                decoration: _inputDecoration('Course/Area of Study'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onChanged: (_) => _updateData(),
              ),
              const SizedBox(height: 32),

              Text('Skills and Work Experience', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              _buildDropdown('Select Skill Area', _selectedSkillArea, _skillAreas, (val) => setState(() => _selectedSkillArea = val)),
              const SizedBox(height: 16),
              _buildDropdown('Years of Work Experience', _selectedExperienceYears, _experienceYearsOptions, (val) => setState(() => _selectedExperienceYears = val)),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text("Do you have a license?"),
                value: _hasLicense,
                onChanged: (val) {
                  setState(() => _hasLicense = val);
                  _updateData();
                },
              ),
              if (_hasLicense)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _buildDropdown('Select Your Class', _selectedLicenseClass, _licenseClasses, (val) => setState(() => _selectedLicenseClass = val)),
                ),
              const SizedBox(height: 32),

              Text('Language Proficiency', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              _buildDropdown('English', _englishProficiency, _proficiencyLevels, (val) => setState(() => _englishProficiency = val)),
              const SizedBox(height: 12),
              _buildDropdown('French', _frenchProficiency, _proficiencyLevels, (val) => setState(() => _frenchProficiency = val)),
              const SizedBox(height: 12),
              _buildDropdown('Arabic', _arabicProficiency, _proficiencyLevels, (val) => setState(() => _arabicProficiency = val)),
              const SizedBox(height: 12),
              _buildDropdown('Other', _otherLanguageProficiency, _proficiencyLevels, (val) => setState(() => _otherLanguageProficiency = val)),
              const SizedBox(height: 32),

              Text('Passport and Travel Readiness', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text("Do you have a passport?"),
                value: _hasPassport,
                onChanged: (val) {
                  setState(() => _hasPassport = val);
                  _updateData();
                },
              ),
              if (_hasPassport) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passportNumberController,
                  decoration: _inputDecoration('Passport Number'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                  onChanged: (_) => _updateData(),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040),
                    );
                    if (picked != null) {
                      setState(() {
                        _selectedPassportExpiry = picked;
                        _passportExpiryController.text =
                        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                      });
                      _updateData();
                    }
                  },
                  child: AbsorbPointer(
                    child: TextFormField(
                      controller: _passportExpiryController,
                      decoration: _inputDecoration('Expiry Date'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              TextFormField(
                controller: _workDestinationsController,
                decoration: _inputDecoration('Preferred Work Destination(s)'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onChanged: (_) => _updateData(),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _handleNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text("Next"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
