import 'package:flutter_test/flutter_test.dart';
import 'package:lga_viagens/core/utils/offline_expiry.dart';

void main() {
  final now = DateTime(2026, 12, 3, 12);

  test('sem data de expiração nunca expira', () {
    expect(OfflineExpiry.isExpired(null, now: now), isFalse);
    expect(OfflineExpiry.daysLeft(null, now: now), isNull);
    expect(OfflineExpiry.isExpiringSoon(null, now: now), isFalse);
  });

  test('detecta conteúdo expirado', () {
    expect(OfflineExpiry.isExpired(now.subtract(const Duration(days: 1)), now: now), isTrue);
    expect(OfflineExpiry.isExpired(now.add(const Duration(days: 1)), now: now), isFalse);
  });

  test('calcula dias restantes e janela de aviso', () {
    final inThreeDays = now.add(const Duration(days: 3));
    final inThirtyDays = now.add(const Duration(days: 30));

    expect(OfflineExpiry.daysLeft(inThreeDays, now: now), 3);
    expect(OfflineExpiry.isExpiringSoon(inThreeDays, now: now), isTrue);
    expect(OfflineExpiry.isExpiringSoon(inThirtyDays, now: now), isFalse);
    expect(
      OfflineExpiry.isExpiringSoon(now.subtract(const Duration(days: 1)), now: now),
      isFalse,
    );
  });
}
