import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:ticket_widget/ticket_widget.dart';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:typed_data';

import '../../models/job_application.dart';
import '../../models/user_model.dart' as user_model;
import '../../providers/user_provider.dart';

class JobReceiptScreen extends ConsumerWidget {
  final JobApplication application;

  const JobReceiptScreen({super.key, required this.application});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsyncValue = ref.watch(userProvider);
    final adaptiveTheme = AdaptiveTheme.of(context);
    final currentColorScheme = adaptiveTheme.theme.colorScheme;

    return Scaffold(
      backgroundColor: currentColorScheme.surface,
      appBar: AppBar(
        backgroundColor: currentColorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: currentColorScheme.onSurface),
          onPressed: () {
            Navigator.of(context).pop();
            context.go('/jc/home');
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf_outlined, color: currentColorScheme.onSurface),
            onPressed: () async {
              final user = await ref.read(userProvider.future);

              await Printing.layoutPdf(
                onLayout: (PdfPageFormat format) =>
                    _generatePdf(format, application, user),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: userAsyncValue.when(
          data: (user) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: TicketWidget(
                      width: MediaQuery.of(context).size.width * 0.9,
                      height: MediaQuery.of(context).size.height * 0.8,
                      isCornerRounded: true,
                      padding: const EdgeInsets.all(16),
                      color: Colors.teal.shade600,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  'assets/images/logo_job_centre1.png',
                                  height: 60,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            _sectionHeader("📄 Job Details", Colors.white),
                            _infoRow("Job Title", application.title, Colors.white),
                            _infoRow("Company", application.company, Colors.white),
                            _infoRow("Location", application.location, Colors.white),
                            _infoRow(
                              "Salary",
                              application.salary != 0
                                  ? "GHS ${application.salary.toStringAsFixed(2)}"
                                  : "Not specified",
                              Colors.white,
                            ),
                            _infoRow("Job ID", application.id, Colors.white),

                            const SizedBox(height: 24),
                            Divider(color: Colors.white.withOpacity(0.4)),

                            _sectionHeader("🙋 User Details", Colors.white),
                            _infoRow("Full Name", "${user.firstName} ${user.lastName}", Colors.white),
                            _infoRow("Email", user.email, Colors.white),
                            if (application.cvTitle != null)
                              _infoRow("CV Used", application.cvTitle!, Colors.white),

                            const SizedBox(height: 24),
                            Divider(color: Colors.white.withOpacity(0.4)),

                            _sectionHeader("📅 Application", Colors.white),
                            _infoRow("Status", application.status, Colors.white),
                            _infoRow(
                              "Date Applied",
                              application.appliedDate.toLocal().toString().split(' ')[0],
                              Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0, left: 16.0, right: 16.0),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.go('/jc/home');
                      },
                      icon: Icon(Icons.home_outlined, color: currentColorScheme.onPrimary),
                      label: const Text(
                        "Back to Home",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: currentColorScheme.primary),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text("Error fetching user: $error")),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              "$label:",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: color,
              ),
              textAlign: TextAlign.left,
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                color: color,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.5,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Future<Uint8List> _generatePdf(
      PdfPageFormat format,
      JobApplication application,
      user_model.User user,
      ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        build: (context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(24),
            decoration: pw.BoxDecoration(
              color: PdfColors.teal100,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    "📄 Job Application Receipt",
                    style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.SizedBox(height: 16),
                _pdfSection("Job Details", {
                  "Job Title": application.title,
                  "Company": application.company,
                  "Location": application.location,
                  "Salary": application.salary.toString(),
                  "Job ID": application.id,
                }),
                _pdfSection("User Details", {
                  "Full Name": "${user.firstName} ${user.lastName}",
                  "Email": user.email,
                  if (application.cvTitle != null) "CV Used": application.cvTitle!,
                }),
                _pdfSection("Application", {
                  "Status": application.status,
                  "Date Applied": application.appliedDate.toLocal().toString().split(' ')[0],
                }),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _pdfSection(String title, Map<String, String> entries) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 12),
        pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
        pw.SizedBox(height: 8),
        ...entries.entries.map((entry) => pw.Row(
          children: [
            pw.Expanded(
              flex: 4,
              child: pw.Text("${entry.key}:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Expanded(
              flex: 6,
              child: pw.Text(entry.value),
            ),
          ],
        )),
        pw.SizedBox(height: 12),
      ],
    );
  }
}
