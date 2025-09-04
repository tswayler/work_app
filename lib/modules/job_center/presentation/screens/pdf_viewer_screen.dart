import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../widgets/about_me_app_bar.dart';

class PDFViewerScreen extends StatelessWidget {
  final String pdfPath;

  const PDFViewerScreen({super.key, required this.pdfPath});

  bool _isValidUrl(String url) {
    return Uri.tryParse(url)?.hasAbsolutePath ?? false;
  }

  @override
  Widget build(BuildContext context) {
    if (pdfPath.isEmpty || !_isValidUrl(pdfPath)) {
      return const Scaffold(
        body: Center(
          child: Text(
            "Invalid PDF URL",
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AboutMeAppBar(
        title: "View PDF",
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Stack(
        children: [
          SfPdfViewer.network(
            pdfPath,
            canShowScrollHead: true,
            canShowScrollStatus: true,
            onDocumentLoadFailed: (details) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Failed to load PDF: ${details.description}"),
                    backgroundColor: Colors.red,
                  ),
                );
              });
            },
          ),
          const Center(
            child: CircularProgressIndicator(), // Optional: add progress while loading
          ),
        ],
      ),
    );
  }
}
