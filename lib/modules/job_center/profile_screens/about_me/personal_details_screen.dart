import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../data/local_storage.dart';
import '../../presentation/widgets/about_me_app_bar.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';

class PersonalDetailsScreen extends ConsumerStatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  ConsumerState<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends ConsumerState<PersonalDetailsScreen> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController otherNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  DateTime? selectedDate;
  bool isPasswordVisible = false;
  int? userId;

  @override
  void initState() {
    super.initState();
    _loadUserFromLocal();
  }

  Future<void> _loadUserFromLocal() async {
    final user = await LocalStorage.getSavedUser();
    if (user == null) return;

    setState(() {
      userId = user.id;
      firstNameController.text = user.firstName;
      lastNameController.text = user.lastName;
      otherNameController.text = user.otherName;
      emailController.text = user.email;
      passwordController.text = user.password;
      addressController.text = user.address;
      selectedDate = DateTime.tryParse(user.dateOfBirth);
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> _handleUpdate() async {
    final body = {
      "id": userId.toString(),
      "first_name": firstNameController.text.trim(),
      "last_name": lastNameController.text.trim(),
      "other_name": otherNameController.text.trim(),
      "email": emailController.text.trim(),
      "password": passwordController.text.trim(),
      "address": addressController.text.trim(),
      "date_of_birth": selectedDate?.toIso8601String() ?? "",
    };

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2/flutter_api/api/update_user.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['user'] != null) {
        final updatedUser = User.fromJson(responseData['user']);
        await LocalStorage.saveUserJson(jsonEncode(responseData['user']));
        ref.invalidate(userProvider); // ✅ trigger UI refresh
        if (!mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile updated successfully!")),
        );
      } else {
        throw Exception("Update failed");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error updating profile")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AboutMeAppBar(
        title: "Personal Details",
        onBackPressed: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Text(
                "Edit your personal details",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(child: _buildTextField(firstNameController, "First Name")),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField(lastNameController, "Last Name")),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(otherNameController, "Other Name"),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _selectDate(context),
                child: AbsorbPointer(
                  child: TextField(
                    decoration: _inputDecoration("Date of Birth").copyWith(
                      suffixIcon: const Icon(LucideIcons.calendar),
                    ),
                    controller: TextEditingController(
                      text: selectedDate != null
                          ? "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"
                          : "",
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildTextField(emailController, "Email", TextInputType.emailAddress),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: !isPasswordVisible,
                decoration: _inputDecoration("Password").copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(isPasswordVisible ? LucideIcons.eye : LucideIcons.eyeOff),
                    onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildTextField(addressController, "Location / Address"),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _handleUpdate,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.teal.shade800,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Save Changes", style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextField _buildTextField(TextEditingController controller, String label, [TextInputType type = TextInputType.text]) {
    return TextField(
      controller: controller,
      keyboardType: type,
      decoration: _inputDecoration(label),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal, width: 2),
      ),
    );
  }
}
