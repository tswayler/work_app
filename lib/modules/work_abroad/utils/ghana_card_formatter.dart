import 'package:flutter/services.dart';

class GhanaCardFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String text = newValue.text;

    // ✅ Always force prefix
    if (!text.startsWith('GHA-')) {
      text = 'GHA-${text.replaceAll('GHA-', '')}';
    }

    // ✅ Remove everything except GHA- and digits
    text = text.toUpperCase().replaceAll(RegExp(r'[^0-9]'), '');

    // ✅ Always keep GHA- prefix
    String formatted = 'GHA-';

    // ✅ Add first 9 digits
    if (text.isNotEmpty) {
      formatted += text.substring(0, text.length.clamp(0, 9));
    }

    // ✅ Auto-insert hyphen after 9 digits (if user has typed that many)
    if (text.length > 9) {
      formatted += '-${text.substring(9, 10)}'; // only one digit after hyphen
    }

    // ✅ Limit total length to GHA-XXXXXXXXX-X (15 chars)
    if (formatted.length > 15) {
      formatted = formatted.substring(0, 15);
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
