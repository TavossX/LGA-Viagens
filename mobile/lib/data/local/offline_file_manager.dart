import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';

import '../models/download_urls.dart';
import 'app_database.dart';

/// Baixa e guarda localmente os binários de uma viagem (capa, imagens, PDFs)
/// para acesso sem internet.
///
/// Falhas em arquivos individuais são ignoradas para não impedir o restante.
class OfflineFileManager {
  OfflineFileManager({
    required this._database,
    Future<Directory> Function()? rootDirectory,
    Future<List<int>> Function(String url)? downloader,
  })  : _rootDirectory = rootDirectory ?? _defaultRootDirectory,
        _downloader = downloader ?? _defaultDownloader;

  final AppDatabase _database;
  final Future<Directory> Function() _rootDirectory;
  final Future<List<int>> Function(String url) _downloader;

  static Future<Directory> _defaultRootDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}/lga_offline_files');
  }

  static Future<List<int>> _defaultDownloader(String url) async {
    final response = await Dio().get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );

    return response.data ?? const <int>[];
  }

  Future<void> savePackageAssets(String packageId, DownloadUrls urls) async {
    final targets = <_AssetTarget>[];

    if (urls.packageCoverUrl.isNotEmpty) {
      targets.add(_AssetTarget('cover', 'cover', urls.packageCoverUrl));
    }

    for (final item in urls.items) {
      if (item.imageUrl.isNotEmpty) {
        targets.add(
          _AssetTarget('item:${item.packageItemId}:image', 'image', item.imageUrl),
        );
      }
      if (item.voucherPdfUrl != null && item.voucherPdfUrl!.isNotEmpty) {
        targets.add(
          _AssetTarget(
            'item:${item.packageItemId}:voucher',
            'voucherPdf',
            item.voucherPdfUrl!,
          ),
        );
      }
      if (item.documentUrl != null && item.documentUrl!.isNotEmpty) {
        targets.add(
          _AssetTarget(
            'item:${item.packageItemId}:document',
            'documentPdf',
            item.documentUrl!,
          ),
        );
      }
    }

    // shortcut: documentUrls são associados por índice à lista `documents` do
    // /full. Se a ordem divergir no backend, trocar por um id estável.
    for (var index = 0; index < urls.documentUrls.length; index++) {
      targets.add(
        _AssetTarget('document:$index', 'documentPdf', urls.documentUrls[index]),
      );
    }

    if (targets.isEmpty) {
      return;
    }

    final root = await _rootDirectory();
    final dir = Directory('${root.path}/$packageId');
    await dir.create(recursive: true);

    await runWithConcurrency<_AssetTarget>(targets, 4, (target) async {
      try {
        final bytes = await _downloader(target.url);

        if (bytes.isEmpty) {
          return;
        }

        final extension = _extensionFor(target.url, target.kind);
        final file = File('${dir.path}/${_safeName('${target.key}.$extension')}');
        await file.writeAsBytes(bytes, flush: true);

        await _database.upsertFile(
          DownloadedFilesCompanion.insert(
            packageRemoteId: packageId,
            fileKey: target.key,
            kind: target.kind,
            localPath: file.path,
            mimeType: Value(_mimeFor(extension)),
            sizeBytes: Value(bytes.length),
            downloadedAt: DateTime.now(),
          ),
        );
      } catch (_) {
        // Best-effort: um arquivo com falha não impede os demais.
      }
    });

    await _deleteOrphans(packageId, targets.map((target) => target.key));
  }

  /// Remove registros/arquivos antigos que não existem mais no servidor.
  Future<void> _deleteOrphans(String packageId, Iterable<String> freshKeys) async {
    final existing = await _database.filesForPackage(packageId);
    final stale = orphanFileKeys(existing.map((row) => row.fileKey), freshKeys);

    for (final key in stale) {
      final row = existing.firstWhere((row) => row.fileKey == key);

      try {
        final file = File(row.localPath);

        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {
        // Arquivo já ausente/ilegível: segue removendo o registro.
      }

      await _database.deleteFile(packageId, key);
    }
  }

  Future<Map<String, DownloadedFileRow>> filesForPackage(
    String packageId,
  ) async {
    final rows = await _database.filesForPackage(packageId);

    return {for (final row in rows) row.fileKey: row};
  }

  Future<void> clearPackage(String packageId) async {
    await _database.deleteFilesForPackage(packageId);

    final root = await _rootDirectory();
    final dir = Directory('${root.path}/$packageId');

    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  Future<void> clearAll() async {
    await _database.clearAllFiles();

    final root = await _rootDirectory();

    if (await root.exists()) {
      await root.delete(recursive: true);
    }
  }
}

class _AssetTarget {
  const _AssetTarget(this.key, this.kind, this.url);

  final String key;
  final String kind;
  final String url;
}

String _extensionFor(String url, String kind) {
  if (kind == 'voucherPdf' || kind == 'documentPdf') {
    return 'pdf';
  }

  final path = Uri.tryParse(url)?.path.toLowerCase() ?? '';
  for (final extension in const ['jpg', 'jpeg', 'png', 'webp', 'gif']) {
    if (path.endsWith('.$extension')) {
      return extension;
    }
  }

  return kind == 'image' || kind == 'cover' ? 'jpg' : 'bin';
}

String _mimeFor(String extension) {
  return switch (extension) {
    'pdf' => 'application/pdf',
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'webp' => 'image/webp',
    'gif' => 'image/gif',
    _ => 'application/octet-stream',
  };
}

String _safeName(String name) {
  return name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
}

/// Chaves existentes que não estão mais na lista atual (arquivos órfãos).
List<String> orphanFileKeys(
  Iterable<String> existingKeys,
  Iterable<String> freshKeys,
) {
  final fresh = freshKeys.toSet();

  return existingKeys.where((key) => !fresh.contains(key)).toList();
}

/// Executa [task] para cada item, com no máximo [maxConcurrent] em paralelo.
Future<void> runWithConcurrency<T>(
  List<T> items,
  int maxConcurrent,
  Future<void> Function(T item) task,
) async {
  if (items.isEmpty) {
    return;
  }

  var nextIndex = 0;

  Future<void> worker() async {
    while (true) {
      final index = nextIndex++;

      if (index >= items.length) {
        return;
      }

      await task(items[index]);
    }
  }

  final workerCount = min(maxConcurrent, items.length);
  await Future.wait(List.generate(workerCount, (_) => worker()));
}
