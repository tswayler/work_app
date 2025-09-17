// lib/modules/job_center/job_description/apply_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:toastification/toastification.dart';

import '../../auth/auth_state_notifier.dart';
import '../../providers/cv_provider.dart';
import '../../providers/job_application_provider.dart';
import '../../providers/job_provider.dart';
import '../widgets/job_card_compact.dart';
import '../widgets/outlined_list_tile.dart';
import '../widgets/submit_application_button.dart';
import '../../job_description/apply_tab.dart' show showAuthBottomSheet;

class ApplyScreen extends ConsumerStatefulWidget {
  final String jobId;
  const ApplyScreen({super.key, required this.jobId});

  @override
  ConsumerState<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends ConsumerState<ApplyScreen> {
  String? _selectedCvId; // store ID, not title
  bool _isSubmitting = false;

  Future<void> _submitApplication(job) async {
    if (_selectedCvId == null) {
      toastification.show(
        context: context,
        title: const Text('No CV Selected'),
        description: const Text('Please select or upload a CV before applying.'),
        autoCloseDuration: const Duration(seconds: 4),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // Modal loader (no route push)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Lottie.asset('assets/loaders/loader_1.json',
            width: 180, height: 180),
      ),
    );

    try {
      // ✅ Now returns a JobApplication
      final application =
      await ref.read(jobApplicationProvider.notifier).submitApplication(
        jobId: job.id,
        cvId: _selectedCvId!,
      );

      // Close loader
      if (mounted) Navigator.of(context).pop();

      toastification.show(
        context: context,
        title: const Text('Application Submitted'),
        autoCloseDuration: const Duration(seconds: 3),
      );

      // ✅ Navigate to receipt with JobApplication
      if (mounted) {
        context.pushNamed('job-receipt', extra: application);
      }
    } catch (e) {
      if (mounted) Navigator.of(context).pop(); // close loader if error
      toastification.show(
        context: context,
        title: const Text('Error submitting application'),
        description: Text('$e'),
        type: ToastificationType.error,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showCvUploadBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          left: 16,
          right: 16,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'No CV Found',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'You need to upload a CV to apply for jobs. Tap below to go to the upload screen.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/jobcenter/upload-cv');
              },
              child: Text(
                'Go to Upload CV',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final job = ref.watch(jobByIdProvider(widget.jobId));
    final cvsAsync = ref.watch(cvProvider);
    final authState = ref.watch(authStateProvider);
    final isApplied = ref
        .watch(jobApplicationProvider)
        .any((a) => a.id == widget.jobId);

    return Scaffold(
      appBar: AppBar(title: Text(job?.title ?? 'Apply')),
      body: job == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JobCardCompact(
                    jobId: job.id,
                    jobTitle: job.title,
                    companyName: job.companyName,
                    location: job.location,
                    salary: job.salary.toString(),
                    highlights: job.highlights,
                    datePosted: job.datePosted,
                    expirationDate: job.expirationDate,
                  ),
                  const SizedBox(height: 16),

                  // Auth status
                  outlinedListTile(
                    icon: authState == AuthStatus.authenticated
                        ? Icons.verified_user
                        : Icons.warning,
                    color: authState == AuthStatus.authenticated
                        ? Colors.green
                        : Colors.red,
                    title: 'Profile Authentication',
                    subtitle: authState == AuthStatus.authenticated
                        ? 'You are logged in'
                        : 'Please log in to apply',
                    onTap: authState == AuthStatus.authenticated
                        ? null
                        : () => showAuthBottomSheet(context, ref),
                  ),
                  const SizedBox(height: 16),

                  // CV selection
                  cvsAsync.when(
                    loading: () =>
                    const Center(child: CircularProgressIndicator()),
                    error: (err, _) =>
                        Text('Error loading CVs: $err'),
                    data: (cvs) {
                      final hasCvs = cvs.isNotEmpty;
                      return Column(
                        children: [
                          outlinedListTile(
                            icon: _selectedCvId != null
                                ? Icons.description
                                : Icons.upload_file,
                            color: _selectedCvId != null
                                ? Colors.green
                                : Colors.red,
                            title: 'CV Selection',
                            subtitle: _selectedCvId != null
                                ? (cvs.firstWhere((c) =>
                            c.id.toString() ==
                                _selectedCvId)
                                .title)
                                : 'Please select or upload a CV',
                            onTap: hasCvs
                                ? null
                                : _showCvUploadBottomSheet,
                          ),
                          const SizedBox(height: 12),
                          if (hasCvs)
                            DropdownButtonFormField<String>(
                              value: _selectedCvId,
                              decoration: InputDecoration(
                                labelText: 'Select CV',
                                border: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.circular(8)),
                              ),
                              items: cvs.map((cv) {
                                return DropdownMenuItem<String>(
                                  value: cv.id.toString(),
                                  child: Text(cv.title),
                                );
                              }).toList(),
                              onChanged: (val) =>
                                  setState(() => _selectedCvId = val),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Submit button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SubmitApplicationButton(
              isApplied: isApplied,
              isSubmitting: _isSubmitting,
              onSubmit: () {
                if (authState == AuthStatus.guest) {
                  showAuthBottomSheet(context, ref);
                  return;
                }
                _submitApplication(job);
              },
            ),
          ),
        ],
      ),
    );
  }
}
