import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EditStep3AdditionalInfoScreen extends StatefulWidget {
  const EditStep3AdditionalInfoScreen({super.key});

  @override
  State<EditStep3AdditionalInfoScreen> createState() => _EditStep3AdditionalInfoScreenState();
}

class _EditStep3AdditionalInfoScreenState extends State<EditStep3AdditionalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _criminalRecordExplanationController = TextEditingController();
  bool _hasCriminalRecord = false;

  @override
  void dispose() {
    _criminalRecordExplanationController.dispose();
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

  Widget _buildTextField(TextEditingController controller, String label, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: _inputDecoration(label),
      validator: (value) => (value == null || value.isEmpty) ? 'Please enter $label' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile - Step 3"),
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
              const Text("Additional Information", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  // TODO: Add CV upload logic
                },
                icon: const Icon(Icons.upload_file),
                label: const Text("Upload CV"),
              ),
              const SizedBox(height: 32),
              const Text("Do you have any criminal records?", style: TextStyle(fontWeight: FontWeight.bold)),
              SwitchListTile(
                title: const Text("Yes"),
                value: _hasCriminalRecord,
                onChanged: (v) => setState(() => _hasCriminalRecord = v),
              ),
              if (_hasCriminalRecord)
                _buildTextField(_criminalRecordExplanationController, 'Brief explanation', maxLines: 3),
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
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Profile changes saved.")),
                          );
                          context.go('/work-abroad/home');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0056B3),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text("Save Changes"),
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