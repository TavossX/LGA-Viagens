import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/lga_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/local/app_database.dart';
import '../../data/local/offline_file_manager.dart';
import '../../data/repositories/package_repository.dart';
import 'package_offline_screen.dart';

class OfflineStorageScreen extends StatefulWidget {
  const OfflineStorageScreen({
    super.key,
    required this.packageRepository,
    required this.fileManager,
  });

  final PackageRepository packageRepository;
  final OfflineFileManager fileManager;

  @override
  State<OfflineStorageScreen> createState() => _OfflineStorageScreenState();
}

class _OfflineStorageScreenState extends State<OfflineStorageScreen> {
  List<DownloadedTripRow> _trips = const [];
  Map<String, int> _sizes = const {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  int get _totalBytes => _sizes.values.fold(0, (total, size) => total + size);

  Future<void> _load() async {
    final trips = await widget.packageRepository.listDownloaded();
    final sizes = <String, int>{};

    for (final trip in trips) {
      final files = await widget.fileManager.filesForPackage(trip.remoteId);
      var total = utf8.encode(trip.payloadJson).length;

      for (final file in files.values) {
        total += file.sizeBytes;
      }

      sizes[trip.remoteId] = total;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _trips = trips;
      _sizes = sizes;
      _loading = false;
    });
  }

  Future<void> _removeTrip(DownloadedTripRow trip) async {
    final confirmed = await _confirm(
      title: 'Remover "${trip.title}"?',
      message: 'O conteúdo baixado desta viagem será apagado do dispositivo.',
      confirmLabel: 'Remover',
    );

    if (confirmed != true) {
      return;
    }

    await widget.fileManager.clearPackage(trip.remoteId);
    await widget.packageRepository.removeDownload(trip.remoteId);
    await _load();
  }

  Future<void> _clearAll() async {
    final confirmed = await _confirm(
      title: 'Limpar todo o conteúdo offline?',
      message: 'Todas as viagens baixadas serão removidas do dispositivo.',
      confirmLabel: 'Limpar tudo',
    );

    if (confirmed != true) {
      return;
    }

    await widget.fileManager.clearAll();
    await widget.packageRepository.clearAllDownloads();
    await _load();
  }

  Future<bool?> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: LgaColors.error),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openTrip(DownloadedTripRow trip) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PackageOfflineScreen(
          packageRepository: widget.packageRepository,
          fileManager: widget.fileManager,
          travelPackageId: trip.remoteId,
          title: trip.title,
        ),
      ),
    );

    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conteúdo offline'),
        actions: [
          if (_trips.isNotEmpty)
            IconButton(
              onPressed: _clearAll,
              tooltip: 'Limpar tudo',
              icon: const Icon(Icons.delete_sweep_rounded),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }

    if (_trips.isEmpty) {
      return const _EmptyStorage();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        _SummaryCard(tripCount: _trips.length, totalBytes: _totalBytes),
        const SizedBox(height: 16),
        for (final trip in _trips)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _StorageTripCard(
              trip: trip,
              sizeBytes: _sizes[trip.remoteId] ?? 0,
              onOpen: () => _openTrip(trip),
              onRemove: () => _removeTrip(trip),
            ),
          ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.tripCount, required this.totalBytes});

  final int tripCount;
  final int totalBytes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LgaColors.brand50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.offline_pin_rounded, color: LgaColors.brand600),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$tripCount viagem(ns) · ${Formatters.bytes(totalBytes)}',
              style: const TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: LgaColors.neutral800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StorageTripCard extends StatelessWidget {
  const _StorageTripCard({
    required this.trip,
    required this.sizeBytes,
    required this.onOpen,
    required this.onRemove,
  });

  final DownloadedTripRow trip;
  final int sizeBytes;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: LgaColors.brand50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.luggage_rounded,
                  color: LgaColors.brand600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Funnel Sans',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: LgaColors.neutral900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${trip.destination} · '
                      '${Formatters.dateRange(trip.startDate, trip.endDate)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Funnel Sans',
                        fontSize: 12,
                        color: LgaColors.neutral600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${Formatters.bytes(sizeBytes)} · baixado em '
                      '${Formatters.shortDate(trip.lastSyncedAt)}',
                      style: const TextStyle(
                        fontFamily: 'Funnel Sans',
                        fontSize: 11,
                        color: LgaColors.neutral500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemove,
                tooltip: 'Remover',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: LgaColors.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyStorage extends StatelessWidget {
  const _EmptyStorage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: LgaColors.brand50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_download_rounded,
                size: 32,
                color: LgaColors.brand600,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Nenhuma viagem baixada',
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: LgaColors.neutral900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Abra uma viagem e toque em "Baixar" para acessá-la sem internet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 13,
                height: 1.45,
                color: LgaColors.neutral500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
