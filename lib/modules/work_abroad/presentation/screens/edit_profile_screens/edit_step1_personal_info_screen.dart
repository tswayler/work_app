import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EditStep1PersonalInfoScreen extends StatefulWidget {
  const EditStep1PersonalInfoScreen({super.key});

  @override
  State<EditStep1PersonalInfoScreen> createState() => _EditStep1PersonalInfoScreenState();
}

class _EditStep1PersonalInfoScreenState extends State<EditStep1PersonalInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _otherNamesController = TextEditingController();
  final _dobController = TextEditingController();
  final _genderController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _nationalityController = TextEditingController();
  final _ghanaCardNumberController = TextEditingController();
  final _phoneController = TextEditingController();
  final _altPhoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _regionController = TextEditingController();
  final _districtController = TextEditingController();

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey[50],
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF0056B3), width: 1.5),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      decoration: _inputDecoration(label),
      validator: (value) => (value == null || value.isEmpty) ? 'Please enter $label' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile - Step 1"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text("Personal Information", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField(_firstNameController, 'First Name')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField(_lastNameController, 'Last Name')),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(_otherNamesController, 'Other Name(s)'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField(_dobController, 'Date of Birth')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField(_genderController, 'Gender')),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField(_heightController, 'Height')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField(_weightController, 'Weight')),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(_nationalityController, 'Nationality'),
              const SizedBox(height: 16),
              _buildTextField(_ghanaCardNumberController, 'Ghana Card Number'),
              const SizedBox(height: 16),
              _buildTextField(_phoneController, 'Phone Number'),
              const SizedBox(height: 16),
              _buildTextField(_altPhoneController, 'Alternate Phone Number'),
              const SizedBox(height: 16),
              _buildTextField(_emailController, 'Email'),
              const SizedBox(height: 16),
              _buildTextField(_addressController, 'Residential Address'),
              const SizedBox(height: 16),
              _buildTextField(_regionController, 'Region'),
              const SizedBox(height: 16),
              _buildTextField(_districtController, 'District'),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      context.go('/edit-profile/job-info');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0056B3),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text("Next"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
