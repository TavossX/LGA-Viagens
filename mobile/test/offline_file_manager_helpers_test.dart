import 'package:flutter_test/flutter_test.dart';
import 'package:lga_viagens/data/local/offline_file_manager.dart';

void main() {
  group('orphanFileKeys', () {
    test('retorna chaves ausentes na lista atual', () {
      expect(orphanFileKeys(['a', 'b', 'c'], ['a', 'c']), ['b']);
    });

    test('sem órfãos quando todos permanecem', () {
      expect(orphanFileKeys(['a'], ['a', 'b']), isEmpty);
    });

    test('remove tudo quando a lista atual está vazia', () {
      expect(orphanFileKeys(['a', 'b'], const []), ['a', 'b']);
    });
  });

  group('runWithConcurrency', () {
    test('processa todos os itens', () async {
      final done = <int>[];

      await runWithConcurrency<int>([1, 2, 3, 4, 5], 2, (item) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        done.add(item);
      });

      expect(done.length, 5);
      expect(done.toSet(), {1, 2, 3, 4, 5});
    });

    test('respeita o limite de concorrência', () async {
      var active = 0;
      var maxActive = 0;

      await runWithConcurrency<int>(
        List<int>.generate(10, (index) => index),
        3,
        (item) async {
          active++;
          if (active > maxActive) {
            maxActive = active;
          }

          await Future<void>.delayed(const Duration(milliseconds: 5));
          active--;
        },
      );

      expect(maxActive, lessThanOrEqualTo(3));
      expect(maxActive, greaterThan(1));
    });

    test('lista vazia não executa tarefas', () async {
      var calls = 0;

      await runWithConcurrency<int>(const [], 3, (item) async {
        calls++;
      });

      expect(calls, 0);
    });
  });
}
