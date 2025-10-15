import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../providers/auth_provider.dart';
import '../../widgets/registration_success_dialog.dart';
import 'registration_controller.dart';
import 'registration_data.dart';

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
  String? _cvFilePath;

  @override
  void initState() {
    super.initState();
    final data = ref.read(registrationControllerProvider).data;
    _hasCriminalRecord = data.hasCriminalRecord ?? false;
    _criminalRecordExplanationController.text =
        data.criminalRecordExplanation ?? '';
    _agreeDeclaration = data.agreedDeclaration ?? false;
    _agreeConsent = data.agreedConsent ?? false;
    _cvFilePath = data.cvFilePath;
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
      fillColor: theme.colorScheme.surface.withOpacity(0.7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  // CV Upload
  Future<void> _handleCVUpload() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (!mounted) return;

    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      final notifier = ref.read(registrationControllerProvider.notifier);
      final current = ref.read(registrationControllerProvider).data;

      notifier.update(current.copyWith(cvFilePath: path));

      if (!mounted) return;
      setState(() => _cvFilePath = path);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ CV uploaded successfully!')),
      );
    }
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    // ✅ Require CV before submit
    if (_cvFilePath == null || !File(_cvFilePath!).existsSync()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Please upload your CV (PDF) before submitting.')),
      );
      return;
    }

    if (!_agreeDeclaration || !_agreeConsent) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '⚠️ You must agree to the declaration and consent before continuing.',
          ),
        ),
      );
      return;
    }

    if (_hasCriminalRecord &&
        _criminalRecordExplanationController.text.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Please provide an explanation for your criminal record.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Build data to submit
      final notifier = ref.read(registrationControllerProvider.notifier);
      final current = ref.read(registrationControllerProvider).data;

      // Generate registration code
      final random = Random();
      final code = 'IJ${List.generate(8, (_) => random.nextInt(10)).join()}';

      // Update local registration data
      final updated = current.copyWith(
        hasCriminalRecord: _hasCriminalRecord,
        criminalRecordExplanation:
        _criminalRecordExplanationController.text.trim(),
        agreedDeclaration: _agreeDeclaration,
        agreedConsent: _agreeConsent,
        registrationCode: code,
      );
      notifier.update(updated);

      // Submit to API
      await ref.read(authProvider.notifier).register(updated);

      if (!mounted) return;

      // Show success dialog and wait until it’s closed
      await showRegistrationSuccessDialog(context: context, code: code);

      if (!mounted) return;

      // Navigate after dialog closes
      context.go('/register/success'); // adjust to your route
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Registration failed: $e')),
      );
    } finally {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uploadedName =
    (_cvFilePath == null) ? null : _cvFilePath!.split(Platform.pathSeparator).last;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Step 3 • Declarations & Uploads"),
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
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  Text(
                    "Upload CV",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _handleCVUpload,
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text("Upload CV (PDF)"),
                  ),
                  if (uploadedName != null) ...[
                    const SizedBox(height: 8),
                    Text("📄 Uploaded: $uploadedName",
                        style: theme.textTheme.bodyMedium),
                  ],
                  const Divider(height: 32),

                  Text(
                    "Do you have any criminal record?",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SwitchListTile(
                    title: const Text("Yes"),
                    value: _hasCriminalRecord,
                    onChanged: _isSubmitting
                        ? null
                        : (v) => setState(() => _hasCriminalRecord = v),
                  ),
                  if (_hasCriminalRecord)
                    TextFormField(
                      controller: _criminalRecordExplanationController,
                      maxLines: 3,
                      decoration: _inputDecoration("Brief explanation"),
                      enabled: !_isSubmitting,
                    ),
                  const Divider(height: 32),

                  Text(
                    "Declaration & Consent",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  CheckboxListTile(
                    value: _agreeDeclaration,
                    onChanged: _isSubmitting
                        ? null
                        : (v) => setState(() => _agreeDeclaration = v ?? false),
                    title: const Text(
                      "I hereby declare that the information provided is true and accurate.",
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  CheckboxListTile(
                    value: _agreeConsent,
                    onChanged: _isSubmitting
                        ? null
                        : (v) => setState(() => _agreeConsent = v ?? false),
                    title: const Text(
                      "I consent to YEA processing and verifying my data for job matching purposes.",
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  const SizedBox(height: 32),

                  _isSubmitting
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                    onPressed: _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      "Submit Registration →",
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1, 1),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
