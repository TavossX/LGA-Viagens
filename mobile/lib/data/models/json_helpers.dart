Map<String, dynamic> asJsonMap(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }

  throw const FormatException('Estrutura JSON inválida.');
}

List<Map<String, dynamic>> asJsonMapList(Object? value) {
  if (value is List) {
    return value.map(asJsonMap).toList(growable: false);
  }

  return const <Map<String, dynamic>>[];
}

String? asString(Object? value) {
  if (value == null) {
    return null;
  }

  return value.toString();
}

String asRequiredString(Object? value) {
  return asString(value) ?? '';
}

int asInt(Object? value) {
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double asDouble(Object? value) {
  if (value is double) {
    return value;
  }

  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value?.toString() ?? '') ?? 0;
}

bool asBool(Object? value) {
  if (value is bool) {
    return value;
  }

  return value?.toString().toLowerCase() == 'true';
}

DateTime asDate(Object? value) {
  final parsed = asDateOrNull(value);

  if (parsed == null) {
    throw const FormatException('Data inválida na resposta da API.');
  }

  return parsed;
}

DateTime? asDateOrNull(Object? value) {
  if (value == null) {
    return null;
  }

  return DateTime.tryParse(value.toString());
}
