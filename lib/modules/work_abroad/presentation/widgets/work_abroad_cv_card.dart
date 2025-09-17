import 'dart:io';
import 'package:flutter/material.dart';

import '../../models/cv_model.dart';

Widget workAbroadCVCard({
  required BuildContext context,
  required CvModel cv,
  required VoidCallback onOpen,
  required VoidCallback onDelete,
}) {
  final cs = Theme.of(context).colorScheme;
  final textTheme = Theme.of(context).textTheme;

  final String path = cv.fileUrl ?? cv.filePath ?? '';
  final bool hasFile = path.isNotEmpty && File(path).existsSync();

  final String title = cv.fileName ?? 'Curriculum Vitae (CV)';
  final String subtitle = hasFile
      ? 'Stored: ${path.split(Platform.pathSeparator).last}'
      : 'File not found at saved location.';

  return Container(
    margin: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      color: cs.surface, // card base
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: cs.outlineVariant),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // top icon/banner
        Container(
          height: 150,
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withOpacity(0.35),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          alignment: Alignment.center,
          child: Icon(
            hasFile ? Icons.picture_as_pdf : Icons.insert_drive_file_outlined,
            size: 48,
            // show stronger emphasis when file exists; softer/alert tone when missing
            color: hasFile ? cs.primary : cs.error,
          ),
        ),

        // content
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // title
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // subtitle
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurface.withOpacity(0.7),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),

              // actions
              Row(
                children: [
                  // Open
                  TextButton.icon(
                    onPressed: hasFile ? onOpen : null,
                    icon: Icon(Icons.open_in_new, size: 18, color: hasFile ? cs.primary : cs.onSurface.withOpacity(0.38)),
                    label: Text(
                      'Open',
                      style: textTheme.labelLarge?.copyWith(
                        color: hasFile ? cs.primary : cs.onSurface.withOpacity(0.38),
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: hasFile ? cs.primary : cs.onSurface.withOpacity(0.38),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Delete
                  TextButton.icon(
                    onPressed: onDelete,
                    icon: Icon(Icons.delete_outline, size: 18, color: cs.error),
                    label: Text(
                      'Delete',
                      style: textTheme.labelLarge?.copyWith(color: cs.error),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: cs.error,
                    ),
                  ),

                  const Spacer(),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
