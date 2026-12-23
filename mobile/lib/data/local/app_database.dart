import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Viagens baixadas para uso offline.
///
/// O `payloadJson` guarda a resposta completa de
/// `GET /api/v1/travel-packages/{id}/full`, permitindo reconstruir a viagem
/// inteira (itens, vouchers, contatos) sem acesso à rede.
///
/// shortcut: itens/vouchers ficam dentro do JSON em vez de tabelas normalizadas;
/// normalizar quando a UI precisar consultar itens individualmente.
@DataClassName('DownloadedTripRow')
class DownloadedTrips extends Table {  TextColumn get remoteId => text()();
  IntColumn get serverVersion => integer().withDefault(const Constant(0))();
  TextColumn get etag => text().withDefault(const Constant(''))();
  TextColumn get title => text()();
  TextColumn get destination => text()();
  TextColumn get country => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  TextColumn get status => text()();
  TextColumn get coverImageUrl => text().nullable()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  DateTimeColumn get downloadedAt => dateTime()();
  DateTimeColumn get lastSyncedAt => dateTime()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column> get primaryKey => {remoteId};
}

/// Arquivos binários baixados para uso offline (capa, imagens, PDFs).
@DataClassName('DownloadedFileRow')
class DownloadedFiles extends Table {
  TextColumn get packageRemoteId => text()();
  TextColumn get fileKey => text()();
  TextColumn get kind => text()();
  TextColumn get localPath => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  DateTimeColumn get downloadedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {packageRemoteId, fileKey};
}

@DriftDatabase(tables: [DownloadedTrips, DownloadedFiles])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(downloadedFiles);
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'lga_offline');
  }

  Future<DownloadedTripRow?> getTrip(String remoteId) {
    return (select(downloadedTrips)
          ..where((row) => row.remoteId.equals(remoteId)))
        .getSingleOrNull();
  }

  Future<List<DownloadedTripRow>> listTrips() {
    return (select(downloadedTrips)
          ..orderBy([(row) => OrderingTerm(expression: row.startDate)]))
        .get();
  }

  Future<void> upsertTrip(DownloadedTripsCompanion trip) {
    return into(downloadedTrips).insertOnConflictUpdate(trip);
  }

  Future<void> deleteTrip(String remoteId) {
    return (delete(downloadedTrips)
          ..where((row) => row.remoteId.equals(remoteId)))
        .go();
  }

  Future<void> upsertFile(DownloadedFilesCompanion file) {
    return into(downloadedFiles).insertOnConflictUpdate(file);
  }

  Future<List<DownloadedFileRow>> filesForPackage(String remoteId) {
    return (select(downloadedFiles)
          ..where((row) => row.packageRemoteId.equals(remoteId)))
        .get();
  }

  Future<void> deleteFilesForPackage(String remoteId) {
    return (delete(downloadedFiles)
          ..where((row) => row.packageRemoteId.equals(remoteId)))
        .go();
  }

  Future<void> deleteFile(String remoteId, String fileKey) {
    return (delete(downloadedFiles)
          ..where(
            (row) =>
                row.packageRemoteId.equals(remoteId) &
                row.fileKey.equals(fileKey),
          ))
        .go();
  }

  Future<void> clearAllFiles() {
    return delete(downloadedFiles).go();
  }

  Future<void> clearAll() async {
    await delete(downloadedTrips).go();
    await delete(downloadedFiles).go();
  }
}
