// step_1_credentials_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:work_app/modules/work_abroad/presentation/screens/registration/registration_data.dart';
import '../../../utils/ghana_card_formatter.dart';
import 'registration_controller.dart';

class Step1CredentialsScreen extends ConsumerStatefulWidget {
  const Step1CredentialsScreen({super.key});

  @override
  ConsumerState<Step1CredentialsScreen> createState() => _Step1CredentialsScreenState();
}

class _Step1CredentialsScreenState extends ConsumerState<Step1CredentialsScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _otherNamesController = TextEditingController();
  final _dobController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _ghanaCardNumberController = TextEditingController();
  final _phoneController = TextEditingController();
  final _altPhoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyRelationController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();

  // State
  String? _selectedGender;
  String? _selectedNationality = 'Ghanaian';
  String? _selectedRegion;
  String? _selectedDistrict;
  XFile? _frontCardImage;
  XFile? _backCardImage;

  // Dropdown data
  final _genders = ['Male', 'Female'];
  final _regions = [
    'Greater Accra', 'Ashanti', 'Eastern', 'Central', 'Western',
    'Volta', 'Northern', 'Upper East', 'Upper West',
    'Bono', 'Bono East', 'Ahafo', 'Savannah',
    'North East', 'Oti', 'Western North'
  ];
  final Map<String, List<String>> _districtsByRegion = {
    'Greater Accra': ['Accra', 'Tema', 'Ga East'],
    'Ashanti': ['Kumasi', 'Obuasi', 'Ejisu'],
    'Eastern': ['Koforidua', 'Nkawkaw'],
  };

  @override
  void initState() {
    super.initState();
    final savedData = ref.read(registrationControllerProvider);
    _populateFields(savedData);
  }

  void _populateFields(RegistrationData data) {
    _firstNameController.text = data.firstName ?? '';
    _lastNameController.text = data.lastName ?? '';
    _otherNamesController.text = data.middleName ?? '';
    _dobController.text = data.dateOfBirth != null
        ? "${data.dateOfBirth!.year}-${data.dateOfBirth!.month.toString().padLeft(2, '0')}-${data.dateOfBirth!.day.toString().padLeft(2, '0')}"
        : '';
    _heightController.text = data.height ?? '';
    _weightController.text = data.weight ?? '';
    _ghanaCardNumberController.text = data.idNumber ?? '';
    _phoneController.text = data.phone ?? '';
    _emailController.text = data.email ?? '';
    _altPhoneController.text = data.altPhone ?? '';
    _addressController.text = data.residentialAddress ?? '';
    _selectedGender = data.gender;
    _selectedRegion = data.region;
    _selectedDistrict = data.district;
    _selectedNationality = data.nationality ?? 'Ghanaian';
    _emergencyNameController.text = data.nokFullName ?? '';
    _emergencyRelationController.text = data.nokRelationship ?? '';
    _emergencyPhoneController.text = data.nokContact ?? '';
    if (data.frontCardPath != null) _frontCardImage = XFile(data.frontCardPath!);
    if (data.backCardPath != null) _backCardImage = XFile(data.backCardPath!);
  }

  void _updateData({DateTime? dateOfBirth}) {
    final notifier = ref.read(registrationControllerProvider.notifier);
    final current = ref.read(registrationControllerProvider);
    notifier.update(current.copyWith(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      middleName: _otherNamesController.text,
      dateOfBirth: dateOfBirth ?? current.dateOfBirth,
      gender: _selectedGender,
      height: _heightController.text,
      weight: _weightController.text,
      nationality: _selectedNationality,
      idNumber: _ghanaCardNumberController.text,
      phone: _phoneController.text,
      email: _emailController.text, // ✅ ADD THIS LINE
      altPhone: _altPhoneController.text,
      residentialAddress: _addressController.text,
      region: _selectedRegion,
      district: _selectedDistrict,
      nokFullName: _emergencyNameController.text,
      nokRelationship: _emergencyRelationController.text,
      nokContact: _emergencyPhoneController.text,
      frontCardPath: _frontCardImage?.path,
      backCardPath: _backCardImage?.path,
    ));
  }


  Future<void> _selectDOB() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dobController.text =
      '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      _updateData(dateOfBirth: picked);
    }
  }

  Future<void> _pickImage(bool isFront) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        if (isFront) {
          _frontCardImage = image;
        } else {
          _backCardImage = image;
        }
      });
      _updateData();
    }
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    final theme = Theme.of(context);
    return InputDecoration(
      labelText: label,
      hintText: hint,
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

  Widget _buildUploadCard(String label, bool isFront) {
    final theme = Theme.of(context);
    final image = isFront ? _frontCardImage : _backCardImage;

    return InkWell(
      onTap: () => _pickImage(isFront),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(12),
          color: theme.colorScheme.surface,
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (image != null)
              Image.file(File(image.path), height: 80)
            else
              Icon(Icons.upload_file_rounded,
                  size: 40, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text('Upload $label',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final districts = _districtsByRegion[_selectedRegion] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Step 1: Account Details"),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          onChanged: _updateData,
          child: ListView(
            children: [
              // First & Last Name
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _firstNameController,
                      decoration: _inputDecoration("First Name"),
                      validator: _required,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lastNameController,
                      decoration: _inputDecoration("Last Name"),
                      validator: _required,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(controller: _otherNamesController, decoration: _inputDecoration("Other Name(s)")),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dobController,
                readOnly: true,
                onTap: _selectDOB,
                decoration: _inputDecoration("Date of Birth"),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedGender,
                items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (val) {
                  setState(() => _selectedGender = val);
                  _updateData();
                },
                decoration: _inputDecoration("Gender"),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(controller: _heightController, decoration: _inputDecoration("Height (cm)")),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(controller: _weightController, decoration: _inputDecoration("Weight (kg)")),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedNationality,
                items: ['Ghanaian'].map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                onChanged: (val) {
                  setState(() => _selectedNationality = val);
                  _updateData();
                },
                decoration: _inputDecoration("Nationality"),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedRegion,
                items: _regions.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedRegion = val;
                    _selectedDistrict = null;
                  });
                  _updateData();
                },
                decoration: _inputDecoration("Region"),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedDistrict,
                items: districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                onChanged: (val) {
                  setState(() => _selectedDistrict = val);
                  _updateData();
                },
                decoration: _inputDecoration("District"),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _ghanaCardNumberController,
                decoration: _inputDecoration(
                  "Ghana Card Number",
                  hint: "GHA-XXXXXXXXX-X",
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9]')), // ✅ Only allow numbers
                  GhanaCardFormatter(), // ✅ Our custom formatter below
                ],
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return "Ghana Card Number is required";
                  }
                  final regex = RegExp(r'^GHA-\d{9}-\d$');
                  if (!regex.hasMatch(val)) {
                    return "Enter a valid Ghana Card Number (GHA-XXXXXXXXX-X)";
                  }
                  return null;
                },
              ),

              _buildUploadCard("Ghana Card (Front)", true),
              _buildUploadCard("Ghana Card (Back)", false),

              TextFormField(controller: _phoneController, decoration: _inputDecoration("Phone Number")),
              const SizedBox(height: 12),
              TextFormField(controller: _altPhoneController, decoration: _inputDecoration("Alternate Phone")),
              const SizedBox(height: 12),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: _inputDecoration("Email"),
                validator: (val) {
                  if (val == null || val.isEmpty) return "Email is required";
                  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(val)) return "Enter a valid email";
                  return null;
                },
              ),

              const SizedBox(height: 12),
              TextFormField(controller: _emergencyNameController, decoration: _inputDecoration("Emergency Contact Name")),
              const SizedBox(height: 12),
              TextFormField(controller: _emergencyRelationController, decoration: _inputDecoration("Relationship")),
              const SizedBox(height: 12),
              TextFormField(controller: _emergencyPhoneController, decoration: _inputDecoration("Emergency Contact Number")),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _updateData();  // ✅ Save all fields one last time
                    context.push('/register/job-info');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Next"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _required(String? val) => val == null || val.isEmpty ? 'Required' : null;
}
