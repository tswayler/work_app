import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ShortlistLetterData {
  final String recipientName;
  final String verificationCode;
  final String module;
  final String region;
  final String district;
  final String momoNumber;
  final String surname;
  final String firstName;
  final DateTime date;
  final String? logoAssetPath;
  final String? photoAssetPath;
  final String? qrCodeAssetPath;

  ShortlistLetterData({
    required this.recipientName,
    required this.verificationCode,
    required this.module,
    required this.region,
    required this.district,
    required this.momoNumber,
    required this.surname,
    required this.firstName,
    required this.date,
    this.logoAssetPath,
    this.photoAssetPath,
    this.qrCodeAssetPath,
  });
}

Future<Uint8List> generateShortlistLetterPdf(ShortlistLetterData data) async {
  final pdf = pw.Document();

  pw.ImageProvider? logo;
  pw.ImageProvider? photo;
  pw.ImageProvider? qr;

  if (data.logoAssetPath != null) {
    final logoBytes = await rootBundle.load(data.logoAssetPath!);
    logo = pw.MemoryImage(logoBytes.buffer.asUint8List());
  }

  if (data.photoAssetPath != null) {
    final photoBytes = await rootBundle.load(data.photoAssetPath!);
    photo = pw.MemoryImage(photoBytes.buffer.asUint8List());
  }

  if (data.qrCodeAssetPath != null) {
    final qrBytes = await rootBundle.load(data.qrCodeAssetPath!);
    qr = pw.MemoryImage(qrBytes.buffer.asUint8List());
  }

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          // 🟩 Green header
          pw.Container(
            width: double.infinity,
            color: PdfColors.green700,
            padding: const pw.EdgeInsets.symmetric(vertical: 12),
            child: pw.Center(
              child: pw.Text(
                "VERIFIED REGISTRATION DETAILS",
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ),

          pw.SizedBox(height: 24),

          // 🖼️ Row: QR | Logo | Photo
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
            children: [
              if (qr != null) pw.Image(qr, width: 80, height: 80),
              if (logo != null) pw.Image(logo, width: 60, height: 60),
              if (photo != null)
                pw.Container(
                  width: 100,
                  height: 100,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey),
                  ),
                  child: pw.Image(photo, fit: pw.BoxFit.cover),
                ),
            ],
          ),

          pw.SizedBox(height: 28),

          // 📄 Details block (centered)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                _alignedDetail("VERIFICATION CODE:", data.verificationCode, isBold: true),
                pw.SizedBox(height: 12),
                _alignedDetail("Surname:", data.surname),
                pw.SizedBox(height: 12),
                _alignedDetail("First Name:", data.firstName),
                pw.SizedBox(height: 12),
                _alignedDetail("Other Names:", data.recipientName),
                pw.SizedBox(height: 12),
                _alignedDetail("Momo Number:", data.momoNumber),
                pw.SizedBox(height: 12),
                _alignedDetail("Region:", data.region),
                pw.SizedBox(height: 12),
                _alignedDetail("District:", data.district),
                pw.SizedBox(height: 12),
                _alignedDetail("Module:", data.module, isBold: true),
              ],
            ),
          ),

          pw.Spacer(),

          // 📅 Date
          pw.Padding(
            padding: const pw.EdgeInsets.only(right: 32, bottom: 16),
            child: pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                "Date: ${data.date.day}/${data.date.month}/${data.date.year}",
                style: const pw.TextStyle(fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  return pdf.save();
}

// 🧾 Label/value layout with centered alignment
pw.Widget _alignedDetail(String label, String value, {bool isBold = false}) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.center,
    children: [
      pw.SizedBox(
        width: 130,
        child: pw.Text(
          label,
          textAlign: pw.TextAlign.right,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.SizedBox(width: 12),
      pw.SizedBox(
        width: 200,
        child: pw.Text(
          value,
          textAlign: pw.TextAlign.left,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ),
    ],
  );
}
