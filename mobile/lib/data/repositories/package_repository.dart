import 'dart:convert';

import 'package:drift/drift.dart';

import '../local/app_database.dart';
import '../models/package_full.dart';
import '../remote/api_client.dart';
import 'repository_result.dart';

class PackageRepository {
  PackageRepository({
    required this._apiClient,
    required this._database,
  });

  final ApiClient _apiClient;
  final AppDatabase _database;

  /// Busca a viagem completa na API, persiste para uso offline e devolve.
  /// Em caso de falha de conexão, recorre ao conteúdo já baixado.
  Future<RepositoryResult<PackageFull>> fetchPackage(String id) async {
    try {
      final raw = await _apiClient.getPackageFullJson(id);
      final full = PackageFull.fromJson(raw);

      await _persist(full, raw);
      return RepositoryResult<PackageFull>(data: full);
    } on ApiException catch (error) {
      if (error.isConnectionError) {
        final cached = await readLocal(id);

        if (cached != null) {
          return RepositoryResult<PackageFull>(data: cached, fromCache: true);
        }
      }

      rethrow;
    }
  }

  Future<void> _persist(PackageFull full, Map<String, dynamic> raw) async {
    final now = DateTime.now();

    await _database.upsertTrip(
      DownloadedTripsCompanion.insert(
        remoteId: full.package.id,
        serverVersion: Value(full.syncMeta.version),
        etag: Value(full.syncMeta.etag),
        title: full.package.title,
        destination: full.package.destination,
        country: full.package.country,
        startDate: full.package.startDate,
        endDate: full.package.endDate,
        status: full.package.status,
        coverImageUrl: Value(full.package.coverImageUrl),
        expiresAt: Value(full.syncMeta.expiresAt),
        downloadedAt: now,
        lastSyncedAt: now,
        payloadJson: jsonEncode(raw),
      ),
    );
  }

  /// Lê a viagem do banco local (semrede). Retorna `null` se não foi baixada.
  Future<PackageFull?> readLocal(String id) async {
    final row = await _database.getTrip(id);

    if (row == null) {
      return null;
    }

    try {
      return PackageFull.fromJson(asDecodedJson(row.payloadJson));
    } on FormatException {
      return null;
    }
  }

  Future<List<DownloadedTripRow>> listDownloaded() {
    return _database.listTrips();
  }

  Future<DownloadedTripRow?> findLocal(String id) {
    return _database.getTrip(id);
  }

  Future<bool> isDownloaded(String id) async {
    return await _database.getTrip(id) != null;
  }

  Future<void> removeDownload(String id) {
    return _database.deleteTrip(id);
  }

  Future<void> clearAllDownloads() {
    return _database.clearAll();
  }
}

Map<String, dynamic> asDecodedJson(String raw) {
  final decoded = jsonDecode(raw);

  if (decoded is Map<String, dynamic>) {
    return decoded;
  }

  if (decoded is Map) {
    return decoded.map((key, value) => MapEntry(key.toString(), value));
  }

  throw const FormatException('Conteúdo offline inválido.');
}
