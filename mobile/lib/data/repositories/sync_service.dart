import '../local/offline_file_manager.dart';
import '../models/package_full.dart';
import '../remote/api_client.dart';
import 'package_repository.dart';

enum SyncOutcome {
  /// Já estava atualizado no dispositivo.
  upToDate,

  /// Baixado pela primeira vez.
  downloaded,

  /// Havia versão local, mas foi atualizada.
  updated,

  /// Sem conexão, mas há conteúdo baixado disponível.
  offline,

  /// Sem conexão e nada baixado.
  unavailable,

  /// Acesso revogado ou expirado no servidor; conteúdo local removido.
  accessDenied,
}

class SyncResult {
  const SyncResult({
    required this.outcome,
    this.etag,
    this.lastSyncedAt,
    this.expiresAt,
  });

  final SyncOutcome outcome;
  final String? etag;
  final DateTime? lastSyncedAt;
  final DateTime? expiresAt;

  bool get isOffline =>
      outcome == SyncOutcome.offline || outcome == SyncOutcome.unavailable;
}

bool isAccessDeniedStatus(int? statusCode) {
  return statusCode == 403 || statusCode == 404;
}

/// Decide o resultado do sync sem executar I/O.
SyncOutcome decideSyncOutcome({
  required bool hasLocal,
  required bool connected,
  required bool sameEtag,
}) {
  if (!connected) {
    return hasLocal ? SyncOutcome.offline : SyncOutcome.unavailable;
  }

  if (!hasLocal) {
    return SyncOutcome.downloaded;
  }

  return sameEtag ? SyncOutcome.upToDate : SyncOutcome.updated;
}

class SyncService {
  SyncService({
    required this._apiClient,
    required this._repository,
    required this._fileManager,
  });

  final ApiClient _apiClient;
  final PackageRepository _repository;
  final OfflineFileManager _fileManager;

  /// Compara a versão local com o servidor e baixa se necessário.
  Future<SyncResult> syncPackage(String id) async {
    final local = await _repository.findLocal(id);

    final PackageSyncStatus status;
    try {
      status = await _apiClient.getPackageSyncStatus(id, etag: local?.etag);
    } on ApiException catch (error) {
      if (error.isConnectionError) {
        return SyncResult(
          outcome: decideSyncOutcome(
            hasLocal: local != null,
            connected: false,
            sameEtag: false,
          ),
          etag: local?.etag,
          lastSyncedAt: local?.lastSyncedAt,
          expiresAt: local?.expiresAt,
        );
      }

      if (isAccessDeniedStatus(error.statusCode)) {
        await _fileManager.clearPackage(id);
        await _repository.removeDownload(id);
        return const SyncResult(outcome: SyncOutcome.accessDenied);
      }

      rethrow;
    }

    final outcome = decideSyncOutcome(
      hasLocal: local != null,
      connected: true,
      sameEtag: local?.etag == status.etag,
    );

    if (outcome == SyncOutcome.upToDate) {
      return SyncResult(
        outcome: outcome,
        etag: status.etag,
        lastSyncedAt: local!.lastSyncedAt,
        expiresAt: status.expiresAt,
      );
    }

    await _repository.fetchPackage(id);
    await _downloadAssets(id);
    final refreshed = await _repository.findLocal(id);

    return SyncResult(
      outcome: outcome,
      etag: refreshed?.etag ?? status.etag,
      lastSyncedAt: refreshed?.lastSyncedAt,
      expiresAt: refreshed?.expiresAt ?? status.expiresAt,
    );
  }

  /// Baixa capa/imagens/PDFs. Os binários são opcionais: se falharem, o
  /// conteúdo textual já salvo continua disponível.
  Future<void> _downloadAssets(String id) async {
    try {
      final urls = await _apiClient.getDownloadUrls(id);
      await _fileManager.savePackageAssets(id, urls);
    } catch (_) {
      // Silencioso por design: mídia não deve impedir o download da viagem.
    }
  }
}
