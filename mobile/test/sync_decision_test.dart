import 'package:flutter_test/flutter_test.dart';
import 'package:lga_viagens/data/repositories/sync_service.dart';

void main() {
  group('isAccessDeniedStatus', () {
    test('trata 403 e 404 como acesso negado', () {
      expect(isAccessDeniedStatus(403), isTrue);
      expect(isAccessDeniedStatus(404), isTrue);
      expect(isAccessDeniedStatus(500), isFalse);
      expect(isAccessDeniedStatus(null), isFalse);
    });
  });

  group('decideSyncOutcome', () {
    test('sem conexão e sem cache fica indisponível', () {
      expect(
        decideSyncOutcome(hasLocal: false, connected: false, sameEtag: false),
        SyncOutcome.unavailable,
      );
    });

    test('sem conexão com cache cai para offline', () {
      expect(
        decideSyncOutcome(hasLocal: true, connected: false, sameEtag: false),
        SyncOutcome.offline,
      );
    });

    test('primeira sincronização baixa o conteúdo', () {
      expect(
        decideSyncOutcome(hasLocal: false, connected: true, sameEtag: false),
        SyncOutcome.downloaded,
      );
    });

    test('etag diferente atualiza o conteúdo', () {
      expect(
        decideSyncOutcome(hasLocal: true, connected: true, sameEtag: false),
        SyncOutcome.updated,
      );
    });

    test('etag igual mantém como atualizado', () {
      expect(
        decideSyncOutcome(hasLocal: true, connected: true, sameEtag: true),
        SyncOutcome.upToDate,
      );
    });
  });
}
