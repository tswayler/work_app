import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/registration_success_dialog.dart';
import 'registration_controller.dart';

class Step3PersonalInfoScreen extends ConsumerStatefulWidget {
  const Step3PersonalInfoScreen({super.key});

  @override
  ConsumerState<Step3PersonalInfoScreen> createState() =>
      _Step3PersonalInfoScreenState();
}

class _Step3PersonalInfoScreenState
    extends ConsumerState<Step3PersonalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _criminalRecordExplanationController = TextEditingController();

  bool _hasCriminalRecord = false;
  bool _agreeDeclaration = false;
  bool _agreeConsent = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final data = ref.read(registrationControllerProvider);
    _hasCriminalRecord = data.hasCriminalRecord ?? false;
    _criminalRecordExplanationController.text =
        data.criminalRecordExplanation ?? '';
  }

  @override
  void dispose() {
    _criminalRecordExplanationController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    final theme = Theme.of(context);
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: theme.colorScheme.surface,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: theme.dividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide:
        BorderSide(color: theme.colorScheme.primary, width: 1.5),
      ),
    );
  }

  /// ✅ Handle CV Upload
  Future<void> _handleCVUpload() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      final notifier =
      ref.read(registrationControllerProvider.notifier);
      final current = ref.read(registrationControllerProvider);
      notifier.update(current.copyWith(cvFilePath: path));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ CV uploaded successfully!')),
      );
    }
  }

  /// ✅ Submit Registration to API
  Future<void> _handleSubmit() async {
    if (!_agreeDeclaration || !_agreeConsent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                '⚠️ You must agree to the declaration and consent before continuing.')),
      );
      return;
    }

    if (_hasCriminalRecord &&
        _criminalRecordExplanationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                '⚠️ Please provide an explanation for your criminal record.')),
      );
      return;
    }

    // ✅ Start loading state
    setState(() => _isSubmitting = true);

    try {
      final notifier =
      ref.read(registrationControllerProvider.notifier);
      final current = ref.read(registrationControllerProvider);

      // ✅ Generate a code for the user
      final random = Random();
      final code = 'IJ${List.generate(8, (_) => random.nextInt(10)).join()}';

      // ✅ Update the registration data
      notifier.update(current.copyWith(
        hasCriminalRecord: _hasCriminalRecord,
        criminalRecordExplanation:
        _criminalRecordExplanationController.text.trim(),
        agreedDeclaration: _agreeDeclaration,
        agreedConsent: _agreeConsent,
        registrationCode: code,
      ));

      // ✅ Call Laravel API with full RegistrationData
      final result =
      await ref.read(authProvider.notifier).register(ref.read(registrationControllerProvider));

      // ✅ Stop loading state
      setState(() => _isSubmitting = false);

      // ✅ Show Success Dialog
      showRegistrationSuccessDialog(
        context: context,
        code: code,
      );

    } catch (e) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Registration failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final registrationData =
    ref.watch(registrationControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Step 3: Personal Info"),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text("Upload CV", style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _handleCVUpload,
                icon: const Icon(Icons.upload_file),
                label: const Text("Upload your CV"),
              ),
              if (registrationData.cvFilePath != null) ...[
                const SizedBox(height: 8),
                Text(
                    "📄 Uploaded: ${registrationData.cvFilePath!.split(Platform.pathSeparator).last}"),
              ],

              const SizedBox(height: 32),
              Text("Do you have any criminal records?",
                  style: theme.textTheme.titleMedium),
              SwitchListTile(
                title: const Text("Yes"),
                value: _hasCriminalRecord,
                onChanged: (v) =>
                    setState(() => _hasCriminalRecord = v),
              ),
              if (_hasCriminalRecord)
                TextFormField(
                  controller: _criminalRecordExplanationController,
                  maxLines: 3,
                  decoration: _inputDecoration('Brief explanation'),
                ),

              const SizedBox(height: 32),
              CheckboxListTile(
                value: _agreeDeclaration,
                onChanged: (v) =>
                    setState(() => _agreeDeclaration = v ?? false),
                title: const Text(
                    "I hereby declare that the information provided is true."),
              ),
              CheckboxListTile(
                value: _agreeConsent,
                onChanged: (v) =>
                    setState(() => _agreeConsent = v ?? false),
                title: const Text(
                    "I consent to YEA processing my data."),
              ),

              const SizedBox(height: 32),
              _isSubmitting
                  ? const Center(
                child: CircularProgressIndicator(),
              )
                  : ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
                child: const Text("Submit"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
