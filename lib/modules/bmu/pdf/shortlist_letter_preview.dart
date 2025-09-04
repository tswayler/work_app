// lib/widgets/shortlist_letter_preview.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:work_app/modules/bmu/pdf/shortlist_letter.dart';

class ShortlistLetterPreview extends StatefulWidget {
  final ShortlistLetterData data;

  const ShortlistLetterPreview({super.key, required this.data});

  @override
  State<ShortlistLetterPreview> createState() => _ShortlistLetterPreviewState();
}

class _ShortlistLetterPreviewState extends State<ShortlistLetterPreview> {
  String? _pdfPath;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    try {
      final bytes = await generateShortlistLetterPdf(widget.data);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/shortlist_letter.pdf');
      await file.writeAsBytes(bytes);
      if (!mounted) return;
      setState(() {
        _pdfPath = file.path;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load PDF: $e')),
      );
    }
  }

  Future<void> _saveToDevice() async {
    if (_pdfPath == null) return;

    final defaultName =
        'shortlist_letter_${DateTime.now().millisecondsSinceEpoch}.pdf';

    try {
      // Opens the native “Save to…” dialog (Android SAF / iOS Files)
      final params = SaveFileDialogParams(
        sourceFilePath: _pdfPath!,
        fileName: defaultName,
        // You can also add mimeType: 'application/pdf' if you want.
      );

      final savedPath = await FlutterFileDialog.saveFile(params: params);

      if (!mounted) return;
      if (savedPath == null || savedPath.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Save cancelled')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved to: $savedPath')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      // Fallback: copy into app documents if system dialog fails for any reason
      try {
        final docs = await getApplicationDocumentsDirectory();
        final fallback = File('${docs.path}/$defaultName');
        await File(_pdfPath!).copy(fallback.path);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved to app documents: ${fallback.path}'),
          ),
        );
      } catch (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Colors.black; // dark background
    final fg = Colors.white; // light foreground for AppBar

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: const Text('Shortlist Letter Preview'),
        actions: [
          IconButton(
            tooltip: 'Download PDF',
            onPressed: _loading ? null : _saveToDevice,
            icon: const Icon(Icons.download_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white70))
          : PDFView(
        filePath: _pdfPath!,
        backgroundColor: bg, // area around the page
        // nightMode: true, // (Android only) invert PDF if you want true dark pages
        swipeHorizontal: false,
        autoSpacing: true,
        pageFling: true,
      ),
    );
  }
}
