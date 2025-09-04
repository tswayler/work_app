import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/notification.dart';
import '../../providers/notification_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/cv_provider.dart';
import 'package:toastification/toastification.dart';

class AddCVBottomSheet extends ConsumerStatefulWidget {
  const AddCVBottomSheet({super.key});

  @override
  _AddCVBottomSheetState createState() => _AddCVBottomSheetState();
}

class _AddCVBottomSheetState extends ConsumerState<AddCVBottomSheet> {
  final TextEditingController _titleController = TextEditingController();
  PlatformFile? _pickedFile;
  bool _isUploading = false;

  void _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() => _pickedFile = result.files.single);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Upload Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showSuccessFeedback(String title) {
    toastification.show(
      context: context,
      title: const Text("Success"),
      description: Text("CV titled '$title' uploaded successfully."),
      icon: const Icon(Icons.check_circle, color: Colors.white),
      type: ToastificationType.success,
      style: ToastificationStyle.flatColored,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 3),
    );

    ref.read(notificationProvider.notifier).addNotification(
      AppNotification(
        id: DateTime.now().toIso8601String(),
        title: "CV Uploaded",
        body: "Your CV titled '$title' was successfully uploaded.",
        timestamp: DateTime.now(),
        type: NotificationType.cvUpload,
      ),
    );
  }

  Future<void> _uploadCV() async {
    final title = _titleController.text.trim();
    final file = _pickedFile;
    final userAsync = ref.read(userProvider);
    final user = userAsync.asData?.value;

    if (title.isEmpty || file == null || user == null) {
      _showErrorDialog("Please enter a title and select a file.");
      return;
    }

    if (!file.name.toLowerCase().endsWith('.pdf')) {
      _showErrorDialog("Only PDF files are allowed.");
      return;
    }

    setState(() => _isUploading = true);

    try {
      await ref.read(cvProvider.notifier).uploadCV(
        title: title,
        file: File(file.path!),
      );

      setState(() => _isUploading = false);
      _showSuccessFeedback(title);
      if (mounted) Navigator.of(context).pop(); // close bottom sheet
    } catch (e) {
      setState(() => _isUploading = false);
      _showErrorDialog("Upload failed: ${e.toString()}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Add New CV",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: "CV Title",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _pickFile,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_pickedFile?.name ?? "Pick a PDF file"),
                  const Icon(Icons.upload_file, color: Colors.teal),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.bottomRight,
            child: OutlinedButton(
              onPressed: _isUploading ? null : _uploadCV,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.teal),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text(
                _isUploading ? "Uploading..." : "Upload",
                style: const TextStyle(
                  color: Colors.teal,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
