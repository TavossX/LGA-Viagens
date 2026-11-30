class Validators {
  const Validators._();

  static String onlyDigits(String value) {
    return value.replaceAll(RegExp(r'\D'), '');
  }

  static String? fullName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Informe seu nome completo.';
    }

    if (name.length < 3) {
      return 'O nome deve ter no mínimo 3 caracteres.';
    }

    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Informe seu e-mail.';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Informe um e-mail válido.';
    }

    return null;
  }

  static String? phone(String? value) {
    final digits = onlyDigits(value ?? '');

    if (digits.isEmpty) {
      return 'Informe seu telefone.';
    }

    if (digits.length != 10 && digits.length != 11) {
      return 'Informe um telefone com DDD.';
    }

    return null;
  }

  static String? cpf(String? value) {
    final digits = onlyDigits(value ?? '');

    if (digits.isEmpty) {
      return 'Informe seu CPF.';
    }

    if (!_isValidCpf(digits)) {
      return 'Informe um CPF válido.';
    }

    return null;
  }

  static String? password(String? value) {
    final password = value ?? '';

    if (password.isEmpty) {
      return 'Crie uma senha.';
    }

    if (password.length < 8) {
      return 'A senha deve ter no mínimo 8 caracteres.';
    }

    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Inclua ao menos uma letra maiúscula.';
    }

    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Inclua ao menos uma letra minúscula.';
    }

    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Inclua ao menos um número.';
    }

    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) {
      return 'Inclua ao menos um caractere especial.';
    }

    return null;
  }

  static String? passwordConfirmation(String? value, String password) {
    if ((value ?? '').isEmpty) {
      return 'Confirme sua senha.';
    }

    if (value != password) {
      return 'As senhas não coincidem.';
    }

    return null;
  }

  static bool _isValidCpf(String digits) {
    if (digits.length != 11 || digits.split('').toSet().length == 1) {
      return false;
    }

    final numbers = digits.codeUnits
        .map((codeUnit) => codeUnit - 48)
        .toList(growable: false);

    for (var position = 9; position < 11; position++) {
      var sum = 0;

      for (var index = 0; index < position; index++) {
        sum += numbers[index] * (position + 1 - index);
      }

      final remainder = sum % 11;
      final expectedDigit = remainder < 2 ? 0 : 11 - remainder;

      if (numbers[position] != expectedDigit) {
        return false;
      }
    }

    return true;
  }
}
