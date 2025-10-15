import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'registration_controller.dart';
import 'registration_data.dart';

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
  final _otherLanguageController = TextEditingController();

  // Education / skills
  String? _selectedEducationLevel;
  String? _selectedSkillArea;
  String? _selectedExperienceYears;
  String? _selectedLicenseClass;
  bool _hasLicense = false;

  // Languages (UI state)
  final Set<String> _languagesSpoken = {}; // English, French, Arabic, (custom)
  bool _otherChecked = false;
  String? _englishProficiency; // required

  // Passport
  bool _hasPassport = false;
  DateTime? _selectedPassportExpiry;

  // Preferred destinations (checkbox group) — stored as CSV string in model
  static const _destOptions = <String>[
    'Europe',
    'Middle East',
    'Africa',
    'North America',
    'Asia',
    'No Preference',
  ];
  final Set<String> _preferredDestinations = {};

  // Dropdown data
  static const _englishProficiencyLevels = ["Basic", "Intermediate", "Advanced", "Fluent"];
  static const _educationLevels = [
    'BECE', 'WASCE/SSCE', 'HND', 'Degree', 'Masters',
    'NVTI Proficiency I', 'NVTI Proficiency II', 'NVTI Proficiency III',
    'NVTI Foundation Certificate', 'NVTI Certificate I', 'NVTI Certificate II',
    'PhD', 'None', 'Other'
  ];
  static const _skillAreas = [
    'Healthcare (Nursing, Caregiving, etc.)',
    'Construction (Masonry, Carpentry, Welding, etc.)',
    'Agriculture & Farming',
    'Hospitality (Hotel Services, Catering, etc.)',
    'Tech (Software Development, Networking, Web Development etc)',
    'Driving',
    'Other',
  ];
  static const _experienceYearsOptions = [
    'Less than 1 year', '1-2 years', '3-5 years', '5-10 years'
  ];
  static const _licenseClasses = ['A', 'B', 'C', 'D', 'E', 'F'];

  @override
  void initState() {
    super.initState();
    final data = ref.read(registrationControllerProvider).data;
    _populateFields(data);
  }

  @override
  void dispose() {
    _courseController.dispose();
    _passportNumberController.dispose();
    _passportExpiryController.dispose();
    _otherLanguageController.dispose();
    super.dispose();
  }

  // --- helpers for CSV <-> list (used for language & destinations) ----------
  Iterable<String> _csvToList(String? csv) {
    if (csv == null || csv.trim().isEmpty) return const <String>[];
    return csv
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }

  String _listToCsv(Iterable<String> items) => items.join(', ');
  // --------------------------------------------------------------------------

  void _populateFields(RegistrationData data) {
    // Education & skills
    _selectedEducationLevel = data.educationLevel;
    _courseController.text = data.courseArea ?? '';
    _selectedSkillArea = data.skillArea;
    _selectedExperienceYears = data.workExperienceYears;
    _hasLicense = data.hasLicense ?? false;
    _selectedLicenseClass = data.licenseClass;

    // ✅ Languages (model uses CSV String? — parse it)
    _languagesSpoken
      ..clear()
      ..addAll(_csvToList(data.languageProficiency));
    _englishProficiency = data.englishProficiency;

    if ((data.otherLanguageProficiency ?? '').trim().isNotEmpty) {
      _otherChecked = true;
      _otherLanguageController.text = data.otherLanguageProficiency!;
      _languagesSpoken.add(data.otherLanguageProficiency!);
    }

    // Passport
    _hasPassport = data.hasPassport ?? false;
    _passportNumberController.text = data.passportNumber ?? '';
    if (data.passportExpiry != null) {
      _selectedPassportExpiry = data.passportExpiry;
      _passportExpiryController.text =
      "${data.passportExpiry!.year}-${data.passportExpiry!.month.toString().padLeft(2, '0')}-${data.passportExpiry!.day.toString().padLeft(2, '0')}";
    }

    // Preferred destinations (CSV in model)
    _preferredDestinations
      ..clear()
      ..addAll(_csvToList(data.preferredDestinations));
  }

  void _persist() {
    final notifier = ref.read(registrationControllerProvider.notifier);
    final current = ref.read(registrationControllerProvider).data;

    // Build languages set (UI) → CSV for model
    final langs = <String>{..._languagesSpoken};
    final custom = _otherLanguageController.text.trim();
    if (_otherChecked && custom.isNotEmpty) {
      langs.add(custom);
    } else {
      if (custom.isNotEmpty) langs.remove(custom);
    }
    if ((_englishProficiency ?? '').isNotEmpty) {
      langs.add('English'); // ensure English appears if proficiency selected
    }

    notifier.update(current.copyWith(
      // Education & skills
      educationLevel: _selectedEducationLevel,
      courseArea: _courseController.text,
      skillArea: _selectedSkillArea,
      workExperienceYears: _selectedExperienceYears,
      hasLicense: _hasLicense,
      licenseClass: _selectedLicenseClass,

      // ✅ Languages saved as CSV string in model
      languageProficiency: _listToCsv(langs),
      englishProficiency: _englishProficiency,
      otherLanguageProficiency: _otherChecked ? custom : null,

      // Passport
      hasPassport: _hasPassport,
      passportNumber: _passportNumberController.text,
      passportExpiry: _selectedPassportExpiry,

      // Preferred destinations saved as CSV in model
      preferredDestinations: _listToCsv(_preferredDestinations),
    ));
  }

  InputDecoration _dec(String label) {
    final theme = Theme.of(context);
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: theme.colorScheme.surface.withOpacity(0.7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  Widget _dd(
      String label,
      String? value,
      List<String> items,
      ValueChanged<String?> onChanged, {
        bool required = true,
      }) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: _dec(label),
      value: value,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (val) {
        onChanged(val);
        _persist();
      },
      validator: required ? (v) => (v == null || v.isEmpty) ? 'Required' : null : null,
    ).animate().fade(duration: 300.ms).slideY(begin: 0.2, end: 0);
  }

  Future<void> _pickPassportExpiry() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedPassportExpiry ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (picked != null) {
      if (!mounted) return;
      setState(() {
        _selectedPassportExpiry = picked;
        _passportExpiryController.text =
        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
      _persist();
    }
  }

  void _handleNext() {
    // Validate language section
    final custom = _otherLanguageController.text.trim();
    final hasAnyLanguage = _languagesSpoken.isNotEmpty || (_otherChecked && custom.isNotEmpty);
    if (!hasAnyLanguage) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please tick at least one language you speak.')),
      );
      return;
    }
    if (_englishProficiency == null || _englishProficiency!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose your English proficiency.')),
      );
      return;
    }

    // Validate destinations
    if (_preferredDestinations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose at least one preferred work destination.')),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      _persist();
      ref.read(registrationControllerProvider.notifier).nextStep();
      context.push('/register/personal-info');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final languagesLeft = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Languages Spoken (Tick all that apply) *'),
        const SizedBox(height: 8),
        _langCheckbox('English'),
        _langCheckbox('French'),
        _langCheckbox('Arabic'),
        Row(
          children: [
            Checkbox(
              value: _otherChecked,
              onChanged: (v) {
                setState(() {
                  _otherChecked = v ?? false;
                  if (!_otherChecked) {
                    final txt = _otherLanguageController.text.trim();
                    if (txt.isNotEmpty) _languagesSpoken.remove(txt);
                    _otherLanguageController.clear();
                  }
                });
                _persist();
              },
            ),
            const Text('Other (Specify):'),
          ],
        ),
        if (_otherChecked)
          Padding(
            padding: const EdgeInsets.only(left: 12.0, right: 8.0, bottom: 8.0),
            child: TextFormField(
              controller: _otherLanguageController,
              decoration: _dec('Enter other language'),
              onChanged: (_) {
                final txt = _otherLanguageController.text.trim();
                setState(() {
                  _languagesSpoken.removeWhere((l) => l == txt);
                  if (txt.isNotEmpty) _languagesSpoken.add(txt);
                });
                _persist();
              },
            ),
          ),
      ],
    );

    final englishRight = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Proficiency in English Language *'),
        const SizedBox(height: 8),
        _dd(
          'Choose Proficiency in English',
          _englishProficiency,
          _englishProficiencyLevels,
              (val) => setState(() => _englishProficiency = val),
        ),
      ],
    );

    // Preferred destinations checklist
    final destinationsBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preferred Work Destination(s) *',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ..._destOptions.map((opt) {
          final checked = _preferredDestinations.contains(opt);
          return CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: checked,
            title: Text(opt),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) {
              setState(() {
                if (v == true) {
                  if (opt == 'No Preference') {
                    _preferredDestinations
                      ..clear()
                      ..add('No Preference');
                  } else {
                    _preferredDestinations.remove('No Preference');
                    _preferredDestinations.add(opt);
                  }
                } else {
                  _preferredDestinations.remove(opt);
                }
              });
              _persist();
            },
          );
        }),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Step 2 • Job Information"),
        backgroundColor: theme.colorScheme.surface.withOpacity(0.9),
        elevation: 1,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primary.withOpacity(0.05),
              theme.colorScheme.surface.withOpacity(0.8),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              onChanged: _persist,
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  Text('Educational Background',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _dd('Education Level', _selectedEducationLevel, _educationLevels,
                          (val) => setState(() => _selectedEducationLevel = val)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _courseController,
                    decoration: _dec('Course/Area of Study'),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                    onChanged: (_) => _persist(),
                  ),
                  const SizedBox(height: 32),

                  Text('Skills & Work Experience',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _dd('Skill Area', _selectedSkillArea, _skillAreas,
                          (val) => setState(() => _selectedSkillArea = val)),
                  const SizedBox(height: 16),
                  _dd('Years of Work Experience', _selectedExperienceYears, _experienceYearsOptions,
                          (val) => setState(() => _selectedExperienceYears = val)),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text("Do you have a driver’s license?"),
                    value: _hasLicense,
                    onChanged: (val) {
                      setState(() => _hasLicense = val);
                      _persist();
                    },
                  ),
                  if (_hasLicense)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _dd('License Class', _selectedLicenseClass, _licenseClasses,
                              (val) => setState(() => _selectedLicenseClass = val),
                          required: false),
                    ),
                  const SizedBox(height: 32),

                  Center(
                    child: Text('Language Proficiency',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 680;
                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: languagesLeft),
                            const SizedBox(width: 24),
                            Expanded(child: englishRight),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          languagesLeft,
                          const SizedBox(height: 16),
                          englishRight,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  destinationsBlock,
                  const SizedBox(height: 32),

                  Text('Passport & Readiness',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text("Do you have a passport?"),
                    value: _hasPassport,
                    onChanged: (val) {
                      setState(() => _hasPassport = val);
                      _persist();
                    },
                  ),
                  if (_hasPassport) ...[
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passportNumberController,
                      decoration: _dec('Passport Number'),
                      validator: (v) => _hasPassport && (v == null || v.isEmpty) ? 'Required' : null,
                      onChanged: (_) => _persist(),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _pickPassportExpiry,
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: _passportExpiryController,
                          decoration: _dec('Passport Expiry Date'),
                          validator: (v) => _hasPassport && (v == null || v.isEmpty) ? 'Required' : null,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: _handleNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text("Next →", style: TextStyle(fontSize: 18)),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helpers
  Widget _langCheckbox(String label) {
    final checked = _languagesSpoken.contains(label);
    return CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      value: checked,
      onChanged: (v) {
        setState(() {
          if (v == true) {
            _languagesSpoken.add(label);
          } else {
            _languagesSpoken.remove(label);
          }
        });
        _persist();
      },
      title: Text(label),
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}
