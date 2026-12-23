import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lga_viagens/core/connectivity/connectivity_monitor.dart';

void main() {
  test('hasConnection detecta rede ativa', () {
    expect(hasConnection(<ConnectivityResult>[ConnectivityResult.none]), isFalse);
    expect(hasConnection(<ConnectivityResult>[ConnectivityResult.wifi]), isTrue);
    expect(
      hasConnection(<ConnectivityResult>[
        ConnectivityResult.none,
        ConnectivityResult.mobile,
      ]),
      isTrue,
    );
    expect(hasConnection(<ConnectivityResult>[]), isFalse);
  });
}
