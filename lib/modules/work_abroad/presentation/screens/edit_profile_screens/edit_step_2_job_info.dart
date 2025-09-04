import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EditStep2JobInfoScreen extends StatefulWidget {
  const EditStep2JobInfoScreen({super.key});

  @override
  State<EditStep2JobInfoScreen> createState() => _EditStep2JobInfoScreenState();
}

class _EditStep2JobInfoScreenState extends State<EditStep2JobInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  final _educationLevelController = TextEditingController();
  final _courseController = TextEditingController();
  final _skillAreaController = TextEditingController();
  final _experienceYearsController = TextEditingController();
  final _licenseClassController = TextEditingController();
  final _passportNumberController = TextEditingController();
  final _passportExpiryController = TextEditingController();
  final _workDestinationsController = TextEditingController();

  bool _hasLicense = false;
  bool _hasPassport = false;

  @override
  void dispose() {
    _educationLevelController.dispose();
    _courseController.dispose();
    _skillAreaController.dispose();
    _experienceYearsController.dispose();
    _licenseClassController.dispose();
    _passportNumberController.dispose();
    _passportExpiryController.dispose();
    _workDestinationsController.dispose();
    super.dispose();
  }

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
        title: const Text("Edit Profile - Step 2"),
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
              const Text("Job Information", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildTextField(_educationLevelController, 'Educational Level'),
              const SizedBox(height: 16),
              _buildTextField(_courseController, 'Course/Area of Study'),
              const SizedBox(height: 16),
              _buildTextField(_skillAreaController, 'Skill Area'),
              const SizedBox(height: 16),
              _buildTextField(_experienceYearsController, 'Years of Work Experience'),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text("Do you have a license?"),
                value: _hasLicense,
                onChanged: (val) => setState(() => _hasLicense = val),
              ),
              if (_hasLicense)
                _buildTextField(_licenseClassController, 'License Class'),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text("Do you have a passport?"),
                value: _hasPassport,
                onChanged: (val) => setState(() => _hasPassport = val),
              ),
              if (_hasPassport) ...[
                _buildTextField(_passportNumberController, 'Passport Number'),
                const SizedBox(height: 16),
                _buildTextField(_passportExpiryController, 'Passport Expiry Date'),
              ],
              const SizedBox(height: 16),
              _buildTextField(_workDestinationsController, 'Preferred Work Destination(s)'),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text("Back"),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context.go('/edit-profile/additional-info');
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
            ],
          ),
        ),
      ),
    );
  }
}
