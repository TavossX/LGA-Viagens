/// Regras de validade do conteúdo baixado para uso offline.
class OfflineExpiry {
  const OfflineExpiry._();

  static const int warningWindowDays = 7;

  static bool isExpired(DateTime? expiresAt, {DateTime? now}) {
    if (expiresAt == null) {
      return false;
    }

    return !expiresAt.isAfter(now ?? DateTime.now());
  }

  /// Dias inteiros restantes até expirar (pode ser negativo se já expirou).
  static int? daysLeft(DateTime? expiresAt, {DateTime? now}) {
    if (expiresAt == null) {
      return null;
    }

    return expiresAt.difference(now ?? DateTime.now()).inDays;
  }

  static bool isExpiringSoon(DateTime? expiresAt, {DateTime? now}) {
    final days = daysLeft(expiresAt, now: now);

    return days != null && days >= 0 && days <= warningWindowDays;
  }
}
