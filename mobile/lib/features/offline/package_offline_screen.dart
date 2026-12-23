import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/lga_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/labels.dart';
import '../../core/utils/offline_expiry.dart';
import '../../data/local/app_database.dart';
import '../../data/local/offline_file_manager.dart';
import '../../data/models/package_full.dart';
import '../../data/repositories/package_repository.dart';

class PackageOfflineScreen extends StatefulWidget {
  const PackageOfflineScreen({
    super.key,
    required this.packageRepository,
    required this.fileManager,
    required this.travelPackageId,
    required this.title,
  });

  final PackageRepository packageRepository;
  final OfflineFileManager fileManager;
  final String travelPackageId;
  final String title;

  @override
  State<PackageOfflineScreen> createState() => _PackageOfflineScreenState();
}

class _PackageOfflineScreenState extends State<PackageOfflineScreen> {
  PackageFull? _full;
  Map<String, DownloadedFileRow> _files = const {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final full = await widget.packageRepository.readLocal(
      widget.travelPackageId,
    );
    final files = await widget.fileManager.filesForPackage(
      widget.travelPackageId,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _full = full;
      _files = files;
      _loading = false;
    });
  }

  Future<void> _openFile(String path) async {
    final result = await OpenFilex.open(path);

    if (result.type != ResultType.done && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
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

    final full = _full;

    if (full == null) {
      return const _OfflineEmpty();
    }

    final expiresAt = full.syncMeta.expiresAt;

    if (OfflineExpiry.isExpired(expiresAt)) {
      return const _OfflineExpired();
    }

    final visibleItems =
        full.items.where((item) => item.isVisibleToClient).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final visibleContacts =
        full.contacts.where((contact) => contact.isVisibleToClient).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        if (OfflineExpiry.isExpiringSoon(expiresAt)) ...[
          _ExpiryBanner(daysLeft: OfflineExpiry.daysLeft(expiresAt) ?? 0),
          const SizedBox(height: 16),
        ],
        _OfflineHero(
          full: full,
          coverPath: _files['cover']?.localPath,
        ),
        if (visibleItems.isNotEmpty) ...[
          const SizedBox(height: 24),
          const _SectionTitle(title: 'Roteiro'),
          const SizedBox(height: 12),
          ...visibleItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _OfflineItemCard(
                item: item,
                imagePath: _files['item:${item.id}:image']?.localPath,
                documentPath: _files['item:${item.id}:document']?.localPath,
                onOpenDocument: _openFile,
              ),
            ),
          ),
        ],
        if (full.documents.isNotEmpty) ...[
          const SizedBox(height: 12),
          const _SectionTitle(title: 'Documentos'),
          const SizedBox(height: 12),
          ...full.documents.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _OfflineDocumentCard(
                    document: entry.value,
                    localPath: _files['document:${entry.key}']?.localPath,
                    onOpen: _openFile,
                  ),
                ),
              ),
        ],
        if (full.vouchers.isNotEmpty) ...[
          const SizedBox(height: 12),
          const _SectionTitle(title: 'Vouchers'),
          const SizedBox(height: 12),
          ...full.vouchers.map(
            (voucher) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _OfflineVoucherCard(
                voucher: voucher,
                onOpen: _openFile,
                pdfPath: voucher.packageItemId == null
                    ? null
                    : _files['item:${voucher.packageItemId}:voucher']
                        ?.localPath,
              ),
            ),
          ),
        ],
        if (visibleContacts.isNotEmpty) ...[
          const SizedBox(height: 12),
          const _SectionTitle(title: 'Contatos'),
          const SizedBox(height: 12),
          ...visibleContacts.map(
            (contact) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _OfflineContactCard(contact: contact),
            ),
          ),
        ],
      ],
    );
  }
}

class _OfflineHero extends StatelessWidget {
  const _OfflineHero({required this.full, this.coverPath});

  final PackageFull full;
  final String? coverPath;

  @override
  Widget build(BuildContext context) {
    final info = full.package;
    final cover = coverPath;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          Positioned.fill(
            child: cover != null
                ? Image.file(
                    File(cover),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _HeroGradient(),
                  )
                : const _HeroGradient(),
          ),
          if (cover != null)
            const Positioned.fill(
              child: ColoredBox(color: Color(0x99000000)),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.destination,
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  info.title,
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 14,
                    height: 1.4,
                    color: Color(0xCCFFFFFF),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      size: 16,
                      color: Color(0xB3FFFFFF),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        Formatters.dateRange(info.startDate, info.endDate),
                        style: const TextStyle(
                          fontFamily: 'Funnel Sans',
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                if (full.syncMeta.lastModified != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Conteúdo offline atualizado em '
                    '${Formatters.shortDate(full.syncMeta.lastModified!)}',
                    style: const TextStyle(
                      fontFamily: 'Funnel Sans',
                      fontSize: 11,
                      color: Color(0x99FFFFFF),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroGradient extends StatelessWidget {
  const _HeroGradient();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[LgaColors.brand800, LgaColors.brand900],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: LgaColors.neutral900,
      ),
    );
  }
}

class _OfflineItemCard extends StatelessWidget {
  const _OfflineItemCard({
    required this.item,
    required this.onOpenDocument,
    this.imagePath,
    this.documentPath,
  });

  final PackageItem item;
  final String? imagePath;
  final String? documentPath;
  final Future<void> Function(String path) onOpenDocument;

  @override
  Widget build(BuildContext context) {
    final description = item.description?.trim();
    final hasDescription = description != null && description.isNotEmpty;
    final image = imagePath;
    final document = documentPath;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (image != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(image),
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: LgaColors.brand50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    itemTypeIcon(item.type),
                    size: 20,
                    color: LgaColors.brand600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        itemTypeLabel(item.type).toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'Funnel Sans',
                          fontSize: 10,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                          color: LgaColors.brand600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontFamily: 'Funnel Sans',
                          fontSize: 15,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: LgaColors.neutral900,
                        ),
                      ),
                      if (item.startAt != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          Formatters.timeRange(item.startAt!, item.endAt),
                          style: const TextStyle(
                            fontFamily: 'Funnel Sans',
                            fontSize: 12,
                            color: LgaColors.neutral600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (item.location != null) ...[
              const SizedBox(height: 8),
              _MetaLine(icon: Icons.place_outlined, text: item.location!),
            ],
            if (item.confirmationCode != null) ...[
              const SizedBox(height: 6),
              _MetaLine(
                icon: Icons.confirmation_number_outlined,
                text: 'Confirmação: ${item.confirmationCode}',
              ),
            ],
            if (hasDescription) ...[
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 13,
                  height: 1.5,
                  color: LgaColors.neutral600,
                ),
              ),
            ],
            if (document != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => onOpenDocument(document),
                icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                label: const Text('Abrir documento'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: LgaColors.neutral400),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 12,
              height: 1.45,
              color: LgaColors.neutral600,
            ),
          ),
        ),
      ],
    );
  }
}

class _OfflineDocumentCard extends StatelessWidget {
  const _OfflineDocumentCard({
    required this.document,
    required this.onOpen,
    this.localPath,
  });

  final PackageDocument document;
  final String? localPath;
  final Future<void> Function(String path) onOpen;

  @override
  Widget build(BuildContext context) {
    final path = localPath;

    return Card(
      child: ListTile(
        leading: const Icon(
          Icons.description_outlined,
          color: LgaColors.brand600,
        ),
        title: Text(document.title),
        subtitle: Text(_formatSize(document.sizeBytes)),
        trailing: path == null
            ? null
            : const Icon(Icons.offline_pin_rounded, color: LgaColors.success),
        onTap: path == null ? null : () => onOpen(path),
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).round()} KB';
    }
    return '$bytes B';
  }
}

class _OfflineVoucherCard extends StatelessWidget {
  const _OfflineVoucherCard({
    required this.voucher,
    required this.onOpen,
    this.pdfPath,
  });

  final PackageVoucher voucher;
  final String? pdfPath;
  final Future<void> Function(String path) onOpen;

  @override
  Widget build(BuildContext context) {
    final path = pdfPath;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: LgaColors.neutral200),
              ),
              child: QrImageView(
                data: voucher.qrPayload,
                size: 64,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    voucher.code,
                    style: const TextStyle(
                      fontFamily: 'Funnel Sans',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: LgaColors.neutral900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    voucherTypeLabel(voucher.type),
                    style: const TextStyle(
                      fontFamily: 'Funnel Sans',
                      fontSize: 12,
                      color: LgaColors.neutral600,
                    ),
                  ),
                  if (path != null)
                    TextButton.icon(
                      onPressed: () => onOpen(path),
                      icon: const Icon(
                        Icons.picture_as_pdf_rounded,
                        size: 18,
                      ),
                      label: const Text('Abrir PDF'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineContactCard extends StatelessWidget {
  const _OfflineContactCard({required this.contact});

  final PackageContact contact;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      if (contact.role != null) contact.role!,
      if (contact.phone != null) contact.phone!,
      if (contact.whatsApp != null) 'WhatsApp ${contact.whatsApp}',
      if (contact.email != null) contact.email!,
    ];

    return Card(
      child: ListTile(
        leading: const Icon(Icons.contact_phone_rounded,
            color: LgaColors.brand600),
        title: Text(contact.name),
        subtitle: details.isEmpty ? null : Text(details.join(' · ')),
      ),
    );
  }
}

class _ExpiryBanner extends StatelessWidget {
  const _ExpiryBanner({required this.daysLeft});

  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final label = daysLeft <= 0
        ? 'Este conteúdo offline expira hoje. Conecte-se para atualizar.'
        : 'Este conteúdo offline expira em $daysLeft dia(s). '
            'Conecte-se para atualizar.';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LgaColors.warningBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule_rounded, color: LgaColors.warning, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 12,
                height: 1.4,
                color: LgaColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineEmpty extends StatelessWidget {
  const _OfflineEmpty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: LgaColors.neutral400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Conteúdo offline indisponível',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: LgaColors.neutral900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Baixe esta viagem enquanto estiver conectado para acessá-la sem internet.',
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

class _OfflineExpired extends StatelessWidget {
  const _OfflineExpired();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_clock_rounded,
              size: 48,
              color: LgaColors.neutral400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Conteúdo offline expirado',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: LgaColors.neutral900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Conecte-se à internet e atualize esta viagem para voltar a '
              'acessá-la offline.',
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
