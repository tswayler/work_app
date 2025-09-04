import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:lucide_icons/lucide_icons.dart';

class EngagementLetterScreen extends StatefulWidget {
  const EngagementLetterScreen({super.key});

  @override
  State<EngagementLetterScreen> createState() => _EngagementLetterScreenState();
}

class _EngagementLetterScreenState extends State<EngagementLetterScreen> {
  final PdfViewerController _pdfViewerController = PdfViewerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E), // ✅ Dark AppBar
        title: const Text(
          'Engagement Letter',
          style: TextStyle(
            color: Colors.white, // ✅ White text
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white), // ✅ White icons
      ),
      body: Stack(
        children: [
          SfPdfViewer.asset(
            'assets/pdf/CPA ENGAGEMENT LETTER.pdf', // <- make sure this exists & is listed in pubspec.yaml
            controller: _pdfViewerController,
            canShowScrollStatus: true,
            canShowPaginationDialog: true,
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton.extended(
              onPressed: _downloadPDF,
              icon: const Icon(LucideIcons.download),
              label: const Text('Download'),
              backgroundColor: const Color(0xFF1E1E1E), // ✅ match AppBar
              foregroundColor: Colors.white,
              elevation: 2,
            ),
          ),
        ],
      ),
    );
  }

  void _downloadPDF() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Download started...'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
