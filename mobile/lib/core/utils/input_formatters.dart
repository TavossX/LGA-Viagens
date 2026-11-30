import 'package:flutter/services.dart';

class CpfInputFormatter extends TextInputFormatter {
  const CpfInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 11 ? digits.substring(0, 11) : digits;
    final formatted = _formatCpf(limited);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _formatCpf(String digits) {
    final buffer = StringBuffer();

    for (var index = 0; index < digits.length; index++) {
      if (index == 3 || index == 6) {
        buffer.write('.');
      }

      if (index == 9) {
        buffer.write('-');
      }

      buffer.write(digits[index]);
    }

    return buffer.toString();
  }
}

class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 11 ? digits.substring(0, 11) : digits;
    final formatted = _formatPhone(limited);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _formatPhone(String digits) {
    if (digits.isEmpty) {
      return '';
    }

    final buffer = StringBuffer('(');

    for (var index = 0; index < digits.length; index++) {
      if (index == 2) {
        buffer.write(') ');
      }

      if (digits.length <= 10 && index == 6) {
        buffer.write('-');
      }

      if (digits.length > 10 && index == 7) {
        buffer.write('-');
      }

      buffer.write(digits[index]);
    }

    return buffer.toString();
  }
}
