import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:glassmorphism/glassmorphism.dart';

import 'registration_data.dart';
import 'registration_controller.dart';
import '../../../utils/ghana_card_formatter.dart';
import '../../../providers/geo_providers.dart'; // regions/districts providers

class Step1CredentialsScreen extends ConsumerStatefulWidget {
  const Step1CredentialsScreen({super.key});

  @override
  ConsumerState<Step1CredentialsScreen> createState() =>
      _Step1CredentialsScreenState();
}

class _Step1CredentialsScreenState
    extends ConsumerState<Step1CredentialsScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _otherNamesController = TextEditingController();
  final _dobController = TextEditingController();
  final _ghanaCardNumberController = TextEditingController();
  final _phoneController = TextEditingController();
  final _altPhoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyRelationController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();

  // Local state
  String? _selectedGender;
  String? _selectedNationality = 'Ghanaian';
  int? _selectedRegionId;
  int? _selectedDistrictId;
  String? _selectedRegionName;
  String? _selectedDistrictName;
  XFile? _frontCardImage;
  XFile? _backCardImage;

  // Height/Weight dropdown state (stored as strings in model)
  String? _selectedHeightM; // e.g. "1.75"
  String? _selectedWeightKg; // e.g. "72"

  final _genders = const ['Male', 'Female'];
  final List<String> _nationalities = const ['Ghanaian'];

  // Dropdown sources
  late final List<String> _heightOptionsM; // "0.50", "0.55", ..., "3.00"
  late final List<String> _weightOptionsKg; // "30", "31", ..., "200"

  @override
  void initState() {
    super.initState();

    // Build height list (0.50m..3.00m by 0.05)
    _heightOptionsM = List<String>.generate(
      (((3.00 - 0.50) / 0.05).round() + 1),
          (i) => (0.50 + i * 0.05).toStringAsFixed(2),
    );

    // Build weight list (30..200 by 1kg)
    _weightOptionsKg =
    List<String>.generate(200 - 30 + 1, (i) => (30 + i).toString());

    final savedData = ref.read(registrationControllerProvider).data;
    _populateFields(savedData);
  }

  void _populateFields(RegistrationData data) {
    _firstNameController.text = data.firstName ?? '';
    _lastNameController.text = data.lastName ?? '';
    _otherNamesController.text = data.middleName ?? '';
    // ✅ Enforce Y-m-d in the text field
    _dobController.text = data.dateOfBirth != null
        ? "${data.dateOfBirth!.year}-${data.dateOfBirth!.month.toString().padLeft(2, '0')}-${data.dateOfBirth!.day.toString().padLeft(2, '0')}"
        : '';

    // Height/weight saved as strings; bind to dropdowns
    _selectedHeightM = (data.height ?? '').trim().isEmpty ? null : data.height;
    _selectedWeightKg = (data.weight ?? '').trim().isEmpty ? null : data.weight;

    _ghanaCardNumberController.text = data.ghanaCard ?? '';
    _phoneController.text = data.phone ?? '';
    _emailController.text = data.email ?? '';
    _altPhoneController.text = data.altPhone ?? '';
    _addressController.text = data.residentialAddress ?? '';
    _selectedGender = data.gender;
    _selectedNationality = data.nationality ?? 'Ghanaian';

    _selectedRegionId = data.regionId;
    _selectedDistrictId = data.districtId;
    _selectedRegionName = data.region;
    _selectedDistrictName = data.district;

    _emergencyNameController.text = data.nokFullName ?? '';
    _emergencyRelationController.text = data.nokRelationship ?? '';
    _emergencyPhoneController.text = data.nokContact ?? '';

    if (data.frontCardPath != null) _frontCardImage = XFile(data.frontCardPath!);
    if (data.backCardPath != null) _backCardImage = XFile(data.backCardPath!);
  }

  void _updateData({DateTime? dateOfBirth}) {
    final notifier = ref.read(registrationControllerProvider.notifier);
    final current = ref.read(registrationControllerProvider).data;

    notifier.update(current.copyWith(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      middleName: _otherNamesController.text,
      dateOfBirth: dateOfBirth ?? current.dateOfBirth,
      gender: _selectedGender,
      // ✅ Save dropdowns as strings the API expects (height already in meters)
      height: _selectedHeightM,
      weight: _selectedWeightKg,
      nationality: _selectedNationality,
      ghanaCard: _ghanaCardNumberController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      altPhone: _altPhoneController.text,
      residentialAddress: _addressController.text,
      regionId: _selectedRegionId,
      region: _selectedRegionName,
      districtId: _selectedDistrictId,
      district: _selectedDistrictName,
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
      // ✅ Display as Y-m-d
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
      fillColor: theme.colorScheme.surface.withOpacity(0.7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  Widget _buildUploadCard(String label, bool isFront) {
    final theme = Theme.of(context);
    final image = isFront ? _frontCardImage : _backCardImage;

    return InkWell(
      onTap: () => _pickImage(isFront),
      borderRadius: BorderRadius.circular(12),
      child: GlassmorphicContainer(
        width: double.infinity,
        height: 140,
        borderRadius: 12,
        blur: 20,
        border: 1,
        alignment: Alignment.center,
        linearGradient: LinearGradient(
          colors: [
            theme.colorScheme.surface.withOpacity(0.4),
            theme.colorScheme.surface.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderGradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withOpacity(0.4),
            Colors.transparent,
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(File(image.path), height: 70, fit: BoxFit.cover),
              )
            else
              Icon(Icons.upload_rounded,
                  size: 42, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              'Upload $label',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    ).animate().fade(duration: 400.ms).slideY(begin: 0.2, end: 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Regions & districts from API
    final regionsAsync = ref.watch(regionsProvider);
    final districtsAsync =
    ref.watch(districtsByRegionProvider(_selectedRegionId ?? 0));

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Step 1 • Personal Details"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary.withOpacity(0.1),
                  theme.colorScheme.surface.withOpacity(0.8),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: GlassmorphicContainer(
                width: double.infinity,
                height: double.infinity,
                borderRadius: 24,
                blur: 30,
                border: 0,
                alignment: Alignment.topCenter,
                linearGradient: LinearGradient(
                  colors: [
                    theme.colorScheme.surface.withOpacity(0.45),
                    theme.colorScheme.surface.withOpacity(0.15)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderGradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary.withOpacity(0.4),
                    Colors.transparent
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    onChanged: _updateData,
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          "Personal Information",
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),

                        // Names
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
                        TextFormField(
                          controller: _otherNamesController,
                          decoration: _inputDecoration("Other Name(s)"),
                        ),
                        const SizedBox(height: 12),

                        // DOB + Gender
                        TextFormField(
                          controller: _dobController,
                          readOnly: true,
                          onTap: _selectDOB,
                          decoration: _inputDecoration("Date of Birth (Y-m-d)"),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedGender,
                          items: _genders
                              .map((g) =>
                              DropdownMenuItem(value: g, child: Text(g)))
                              .toList(),
                          onChanged: (val) {
                            setState(() => _selectedGender = val);
                            _updateData();
                          },
                          decoration: _inputDecoration("Gender"),
                          validator: (v) => v == null ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),

                        // Nationality
                        DropdownButtonFormField<String>(
                          value: _selectedNationality,
                          items: _nationalities
                              .map((n) =>
                              DropdownMenuItem(value: n, child: Text(n)))
                              .toList(),
                          onChanged: (val) {
                            setState(() => _selectedNationality = val);
                            _updateData();
                          },
                          decoration: _inputDecoration("Nationality"),
                          validator: (v) => v == null ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),

                        // ✅ Height & Weight (Dropdowns)
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _selectedHeightM,
                                isExpanded: true,
                                decoration: _inputDecoration("Height (m)"),
                                items: _heightOptionsM
                                    .map((h) => DropdownMenuItem(
                                  value: h,
                                  child: Text(h),
                                ))
                                    .toList(),
                                onChanged: (val) {
                                  setState(() => _selectedHeightM = val);
                                  _updateData();
                                },
                                validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _selectedWeightKg,
                                isExpanded: true,
                                decoration: _inputDecoration("Weight (kg)"),
                                items: _weightOptionsKg
                                    .map((w) => DropdownMenuItem(
                                  value: w,
                                  child: Text(w),
                                ))
                                    .toList(),
                                onChanged: (val) {
                                  setState(() => _selectedWeightKg = val);
                                  _updateData();
                                },
                                validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Ghana Card uploads
                        Text("Ghana Card", style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        _buildUploadCard("Front Side", true),
                        const SizedBox(height: 8),
                        _buildUploadCard("Back Side", false),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ghanaCardNumberController,
                          decoration: _inputDecoration(
                            "Ghana Card Number",
                            hint: "GHA-XXXXXXXXX-X",
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[A-Za-z0-9-]')),
                            GhanaCardFormatter(),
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

                        const SizedBox(height: 16),

                        // Contact Details
                        Text("Contact Details",
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneController,
                          decoration: _inputDecoration("Phone Number"),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _altPhoneController,
                          decoration: _inputDecoration("Alternate Phone"),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          decoration: _inputDecoration("Email"),
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return "Email is required";
                            }
                            final emailRegex = RegExp(
                                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!emailRegex.hasMatch(val)) {
                              return "Enter a valid email";
                            }
                            return null;
                          },
                          keyboardType: TextInputType.emailAddress,
                        ),

                        const SizedBox(height: 16),

                        // Region & District (from API)
                        Text("Location", style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),

                        // Regions
                        regionsAsync.when(
                          data: (regions) {
                            if (_selectedRegionId == null &&
                                _selectedRegionName != null) {
                              final match = regions.firstWhere(
                                    (r) =>
                                r.name.toLowerCase() ==
                                    _selectedRegionName!.toLowerCase(),
                                orElse: () => regions.first,
                              );
                              _selectedRegionId = match.id;
                            }

                            return DropdownButtonFormField<int>(
                              value: _selectedRegionId,
                              isExpanded: true,
                              decoration: _inputDecoration("Region"),
                              items: regions
                                  .map((r) => DropdownMenuItem(
                                value: r.id,
                                child: Text(r.name),
                              ))
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedRegionId = val;
                                  _selectedRegionName = regions
                                      .firstWhere((r) => r.id == val)
                                      .name;
                                  _selectedDistrictId = null;
                                  _selectedDistrictName = null;
                                });
                                _updateData();
                              },
                              validator: (v) => v == null ? 'Required' : null,
                            );
                          },
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: LinearProgressIndicator(),
                          ),
                          error: (e, _) => Text(
                            'Failed to load regions',
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Districts
                        districtsAsync.when(
                          data: (districts) {
                            if (_selectedDistrictId == null &&
                                _selectedDistrictName != null) {
                              final match = districts.where((d) =>
                              d.name.toLowerCase() ==
                                  _selectedDistrictName!.toLowerCase());
                              if (match.isNotEmpty) {
                                _selectedDistrictId = match.first.id;
                              }
                            }

                            return DropdownButtonFormField<int>(
                              value: _selectedDistrictId,
                              isExpanded: true,
                              decoration: _inputDecoration("District"),
                              items: districts
                                  .map((d) => DropdownMenuItem(
                                value: d.id,
                                child: Text(d.name),
                              ))
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedDistrictId = val;
                                  _selectedDistrictName = districts
                                      .firstWhere((d) => d.id == val)
                                      .name;
                                });
                                _updateData();
                              },
                              validator: (v) => v == null ? 'Required' : null,
                            );
                          },
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: LinearProgressIndicator(),
                          ),
                          error: (e, _) => Text(
                            'Failed to load districts',
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),

                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressController,
                          decoration: _inputDecoration("Residential Address"),
                        ),
                        const SizedBox(height: 16),

                        // Emergency
                        Text("Emergency Contact",
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emergencyNameController,
                          decoration: _inputDecoration("Contact Person Name"),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emergencyRelationController,
                          decoration: _inputDecoration("Relationship"),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emergencyPhoneController,
                          decoration: _inputDecoration("Contact Number"),
                          keyboardType: TextInputType.phone,
                        ),

                        const SizedBox(height: 24),

                        // Next Button
                        ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              _updateData();
                              ref
                                  .read(registrationControllerProvider.notifier)
                                  .nextStep();
                              context.push('/register/job-info');
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                          ),
                          child: const Text("Next →",
                              style: TextStyle(fontSize: 18)),
                        )
                            .animate()
                            .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1))
                            .fadeIn(duration: 400.ms),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _required(String? val) => val == null || val.isEmpty ? 'Required' : null;
}
