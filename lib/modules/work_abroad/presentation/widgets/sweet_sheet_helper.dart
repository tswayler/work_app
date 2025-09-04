import 'package:flutter/material.dart';
import 'package:sweetsheet/sweetsheet.dart';

class SweetSheetHelper {
  final SweetSheet _sweetSheet = SweetSheet();

  void showApplicationStatus({
    required BuildContext context,
    required bool success,
    required String jobTitle,
    VoidCallback? onClose,
  }) {
    _sweetSheet.show(
      context: context,
      title: Text(
        success ? 'Application Successful' : 'Application Failed',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      description: Text(
        success
            ? 'You have successfully applied for:\n$jobTitle'
            : 'We encountered an issue while applying for:\n$jobTitle',
        style: const TextStyle(color: Color(0xff2D3748)),
      ),
      icon: success ? Icons.check_circle : Icons.error,
      color: CustomSheetColor(
        main: Colors.white,
        accent: success ? const Color(0xff38A169) : const Color(0xffE53E3E),
        icon: success ? const Color(0xff38A169) : const Color(0xffE53E3E),
      ),
      positive: SweetSheetAction(
        title: 'OK',
        onPressed: () {
          Navigator.of(context).pop();
          if (onClose != null) onClose();
        },
      ),
    );
  }
}
