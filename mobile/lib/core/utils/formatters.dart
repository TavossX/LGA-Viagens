import 'package:intl/intl.dart';

class Formatters {
  const Formatters._();

  static final DateFormat _longDate = DateFormat(
    "EEEE, dd 'de' MMMM 'de' y",
    'pt_BR',
  );
  static final DateFormat _shortDate = DateFormat('dd MMM y', 'pt_BR');
  static final DateFormat _dayMonth = DateFormat('dd MMM', 'pt_BR');
  static final DateFormat _time = DateFormat('HH:mm', 'pt_BR');
  static final DateFormat _dateTime = DateFormat('dd/MM/y HH:mm', 'pt_BR');
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: r'R$',
    decimalDigits: 2,
  );

  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static String longDate(DateTime value) =>
      _capitalize(_longDate.format(value.toLocal()));

  static String shortDate(DateTime value) =>
      _capitalize(_shortDate.format(value.toLocal()));

  static String dayMonth(DateTime value) =>
      _capitalize(_dayMonth.format(value.toLocal()));

  static String time(DateTime value) => _time.format(value.toLocal());

  static String dateTime(DateTime value) => _dateTime.format(value.toLocal());

  static String dateRange(DateTime start, DateTime end) {
    final startLabel = _dayMonth.format(start.toLocal());
    final endLabel = _shortDate.format(end.toLocal());
    return '${_capitalize(startLabel)} — ${_capitalize(endLabel)}';
  }

  static String timeRange(DateTime start, DateTime? end) {
    final startLabel = time(start);
    if (end == null) {
      return startLabel;
    }

    final endLabel = time(end);
    return '$startLabel — $endLabel';
  }

  static String currency(num value, [String code = 'BRL']) {
    if (code.toUpperCase() == 'BRL') {
      return _currency.format(value);
    }

    return NumberFormat.simpleCurrency(
      locale: 'pt_BR',
      name: code.toUpperCase(),
      decimalDigits: 2,
    ).format(value);
  }

  static String bytes(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }

    if (bytes >= 1024) {
      return '${(bytes / 1024).round()} KB';
    }

    return '$bytes B';
  }

  static int daysUntil(DateTime date) {
    return dateOnly(date).difference(dateOnly(DateTime.now())).inDays;
  }

  static String countdown(DateTime start) {
    final days = daysUntil(start);

    if (days < 0) {
      return 'Viagem encerrada';
    }

    if (days == 0) {
      return 'Embarque hoje';
    }

    if (days == 1) {
      return 'Falta 1 dia';
    }

    return 'Faltam $days dias';
  }

  static String _capitalize(String value) {
    if (value.isEmpty) {
      return value;
    }

    return value[0].toUpperCase() + value.substring(1);
  }
}
