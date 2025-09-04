// lib/modules/work_abroad/presentation/screens/upload_cv_screen.dart
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/cv_model.dart';
import '../../providers/cv_provider.dart';
import '../widgets/work_abroad_cv_card.dart';

class UploadCVScreen extends ConsumerWidget {
  const UploadCVScreen({super.key});

  Future<void> _pickAndAddCv(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx'],
      withData: false,
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) return;

    final path = result.files.single.path;
    if (path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.errorContainer,
          content: Text(
            'Could not read selected file.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await ref.read(cvProvider.notifier).addFromFile(File(path));
    final cs = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: cs.surface,
        content: Text('CV added.', style: TextStyle(color: cs.onSurface)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cvsAsync = ref.watch(cvProvider);
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My CVs'),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: cvsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Text(
            'Failed to load CVs:\n$err',
            style: textTheme.bodyMedium?.copyWith(color: cs.error),
            textAlign: TextAlign.center,
          ),
        ),
        data: (cvs) {
          if (cvs.isEmpty) {
            return _EmptyState(onAdd: () => _pickAndAddCv(context, ref));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cvs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final CvModel cv = cvs[index];
              return workAbroadCVCard(
                context: context,
                cv: cv,
                onOpen: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: cs.surface,
                      content: Text(
                        'Open: ${cv.fileName ?? cv.fileUrl ?? cv.filePath}',
                        style: TextStyle(color: cs.onSurface),
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                onDelete: () async {
                  if (cv.id == null) return;
                  await ref.read(cvProvider.notifier).removeById(cv.id!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: cs.surface,
                      content: Text('CV removed.', style: TextStyle(color: cs.onSurface)),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: OutlinedButton.icon(
          onPressed: () => _pickAndAddCv(context, ref),
          icon: const Icon(Icons.upload_file),
          label: const Text('Upload CV'),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: cs.primary),
            foregroundColor: cs.primary,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.description, size: 64, color: cs.primary),
            const SizedBox(height: 12),
            Text(
              'No CVs yet',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: cs.onBackground,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tap below to upload your first CV.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: cs.onSurface.withOpacity(0.7)),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload CV'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: cs.primary),
                foregroundColor: cs.primary,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
