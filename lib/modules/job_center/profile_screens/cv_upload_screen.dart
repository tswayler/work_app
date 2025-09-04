
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../config/config.dart';
import '../models/cv.dart';
import '../presentation/widgets/about_me_app_bar.dart';
import '../presentation/widgets/cv_add_bottom_sheet.dart';
import '../presentation/widgets/cv_add_button.dart';
import '../presentation/widgets/cv_card_with_preview.dart';
import '../providers/cv_provider.dart';

class CVUploadScreen extends ConsumerWidget {
  const CVUploadScreen({super.key});

  Future<void> _confirmDeleteCV(BuildContext context, WidgetRef ref, CV cv) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete CV"),
        content: Text("Are you sure you want to delete '${cv.title}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(cvProvider.notifier).deleteCV(cv.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("CV '${cv.title}' deleted.")),
      );
    }
  }

  Widget _buildShimmerPlaceholder() {
    return ListView.builder(
      itemCount: 3,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(12),
            ),
            height: 220,
            padding: const EdgeInsets.all(16),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cvsAsync = ref.watch(cvProvider);

    return Scaffold(
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(160),
        child: AboutMeAppBar(title: "CV Uploads"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: cvsAsync.when(
          loading: _buildShimmerPlaceholder,
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (cvs) {
            if (cvs.isEmpty) {
              return const Center(
                child: Text("No CVs uploaded", style: TextStyle(color: Colors.grey)),
              );
            }

            return ListView.builder(
              itemCount: cvs.length,
              itemBuilder: (context, index) {
                final cv = cvs[index];
                final formattedDate = DateFormat.yMMMMd().format(cv.dateUploaded);

                // ✅ Build correct file URL
                final fullFileUrl = AppConfig.fileUrl(cv.fileUrl);
                debugPrint('🧪 Loading PDF from URL: $fullFileUrl');

                return CVCardWithPreview(
                  pdfPath: fullFileUrl,
                  title: cv.title,
                  dateUploaded: formattedDate,
                  onEdit: () {
                    // Optional: implement editing title
                  },
                  onDelete: () => _confirmDeleteCV(context, ref, cv),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: CVAddButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            builder: (context) => const AddCVBottomSheet(),
          );
        },
      ),
    );
  }
}
