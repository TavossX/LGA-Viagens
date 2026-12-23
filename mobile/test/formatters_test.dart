import 'package:flutter_test/flutter_test.dart';
import 'package:lga_viagens/core/utils/formatters.dart';

void main() {
  test('Formatters.bytes formata B, KB e MB', () {
    expect(Formatters.bytes(512), '512 B');
    expect(Formatters.bytes(2048), '2 KB');
    expect(Formatters.bytes(3 * 1024 * 1024), '3.0 MB');
  });
}
