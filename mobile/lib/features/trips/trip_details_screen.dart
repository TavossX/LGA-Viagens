import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/lga_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/labels.dart';
import '../../core/utils/offline_expiry.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/local/app_database.dart';
import '../../data/local/offline_file_manager.dart';
import '../../data/models/customer_reservation.dart';
import '../../data/models/customer_voucher.dart';
import '../../data/remote/api_client.dart';
import '../../data/repositories/package_repository.dart';
import '../../data/repositories/reservation_repository.dart';
import '../../data/repositories/sync_service.dart';
import '../offline/package_offline_screen.dart';
import '../vouchers/voucher_screen.dart';

class TripDetailsScreen extends StatefulWidget {
  const TripDetailsScreen({
    super.key,
    required this.reservation,
    required this.repository,
    required this.packageRepository,
    required this.syncService,
    required this.fileManager,
  });

  final CustomerReservation reservation;
  final ReservationRepository repository;
  final PackageRepository packageRepository;
  final SyncService syncService;
  final OfflineFileManager fileManager;

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen> {
  CustomerReservationDetails? _details;
  bool _loading = true;
  bool _offline = false;
  String? _error;

  DownloadedTripRow? _download;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    unawaited(_refreshDownloadState());
  }

  Future<void> _refreshDownloadState() async {
    final row = await widget.packageRepository.findLocal(
      widget.reservation.travelPackageId,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _download = row;
    });
  }

  Future<void> _syncTrip() async {
    if (_syncing) {
      return;
    }

    setState(() {
      _syncing = true;
    });

    try {
      final result = await widget.syncService.syncPackage(
        widget.reservation.travelPackageId,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_syncMessage(result.outcome))),
      );
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        await _refreshDownloadState();

        if (mounted) {
          setState(() {
            _syncing = false;
          });
        }
      }
    }
  }

  String _syncMessage(SyncOutcome outcome) {
    return switch (outcome) {
      SyncOutcome.upToDate => 'Conteúdo offline já está atualizado.',
      SyncOutcome.downloaded => 'Viagem baixada para uso offline.',
      SyncOutcome.updated => 'Conteúdo offline atualizado.',
      SyncOutcome.offline => 'Sem conexão. Usando o conteúdo já baixado.',
      SyncOutcome.unavailable =>
        'Sem conexão e nenhum conteúdo baixado desta viagem.',
      SyncOutcome.accessDenied =>
        'Seu acesso a esta viagem foi revogado ou expirou.',
    };
  }

  Future<void> _openOfflineContent() {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PackageOfflineScreen(
          packageRepository: widget.packageRepository,
          fileManager: widget.fileManager,
          travelPackageId: widget.reservation.travelPackageId,
          title: widget.reservation.packageTitle,
        ),
      ),
    );
  }

  Future<void> _load() async {
    final hadDetails = _details != null;

    if (!hadDetails) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final result = await widget.repository.fetchReservation(
        widget.reservation.id,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _details = result.data;
        _offline = result.fromCache;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      if (hadDetails) {
        setState(() {
          _loading = false;
          _offline = error.isConnectionError;
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      } else {
        setState(() {
          _loading = false;
          _offline = error.isConnectionError;
          _error = error.message;
        });
      }
    }
  }

  Future<void> _openVoucher(CustomerVoucher voucher) async {
    try {
      final result = await widget.repository.fetchVoucher(voucher.id);

      if (!mounted) {
        return;
      }

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) =>
              VoucherScreen(voucher: result.data, offline: result.fromCache),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      if (error.isConnectionError) {
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => VoucherScreen(voucher: voucher, offline: true),
          ),
        );
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _details?.packageTitle ?? widget.reservation.packageTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              onPressed: _loading ? null : _load,
              tooltip: 'Atualizar viagem',
              icon: const Icon(Icons.refresh_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: _buildBody(),
      ),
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

    final details = _details;

    if (details == null) {
      return _DetailError(
        message: _error ?? 'Não foi possível carregar os detalhes da viagem.',
        onRetry: _load,
      );
    }

    return Column(
      children: [
        if (_offline)
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: OfflineBanner(),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: _TripHero(details: details),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _OfflineAccessCard(
            download: _download,
            syncing: _syncing,
            onDownload: _syncTrip,
            onOpen: _openOfflineContent,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          color: Colors.white,
          child: const TabBar(
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              Tab(
                icon: Icon(Icons.timeline_rounded, size: 20),
                text: 'Roteiro',
              ),
              Tab(
                icon: Icon(Icons.confirmation_number_outlined, size: 20),
                text: 'Meus vouchers',
              ),
              Tab(
                icon: Icon(Icons.contacts_rounded, size: 20),
                text: 'Contatos',
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            children: [
              _ItineraryTab(details: details),
              _VouchersTab(
                vouchers: details.vouchers,
                onOpenVoucher: _openVoucher,
              ),
              _ContactsTab(contacts: details.usefulContacts),
            ],
          ),
        ),
      ],
    );
  }
}

class _OfflineAccessCard extends StatelessWidget {
  const _OfflineAccessCard({
    required this.download,
    required this.syncing,
    required this.onDownload,
    required this.onOpen,
  });

  final DownloadedTripRow? download;
  final bool syncing;
  final Future<void> Function() onDownload;
  final Future<void> Function() onOpen;

  @override
  Widget build(BuildContext context) {
    final downloaded = download != null;
    final expiresAt = download?.expiresAt;
    final expired = downloaded && OfflineExpiry.isExpired(expiresAt);
    final expiringSoon =
        downloaded && !expired && OfflineExpiry.isExpiringSoon(expiresAt);
    final daysLeft = OfflineExpiry.daysLeft(expiresAt);

    final title = !downloaded
        ? 'Uso offline'
        : expired
            ? 'Conteúdo offline expirado'
            : 'Disponível offline';

    final subtitle = !downloaded
        ? 'Baixe o roteiro e os vouchers para consultar sem internet.'
        : expired
            ? 'Atualize para voltar a acessar sem internet.'
            : 'Baixado em ${Formatters.shortDate(download!.lastSyncedAt)}'
                '${expiringSoon ? ' · expira em $daysLeft dia(s)' : ''}';

    return Card(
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
              child: Icon(
                expired
                    ? Icons.lock_clock_rounded
                    : downloaded
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_download_rounded,
                color: LgaColors.brand600,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Funnel Sans',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: LgaColors.neutral900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Funnel Sans',
                      fontSize: 12,
                      height: 1.4,
                      color: LgaColors.neutral600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (syncing)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            else if (expired)
              FilledButton(
                onPressed: onDownload,
                child: const Text('Atualizar'),
              )
            else if (downloaded)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: onDownload,
                    tooltip: 'Atualizar conteúdo offline',
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                  ),
                  FilledButton.tonal(
                    onPressed: onOpen,
                    child: const Text('Abrir'),
                  ),
                ],
              )
            else
              FilledButton(
                onPressed: onDownload,
                child: const Text('Baixar'),
              ),
          ],
        ),
      ),
    );
  }
}

class _TripHero extends StatelessWidget {
  const _TripHero({required this.details});

  final CustomerReservationDetails details;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[LgaColors.brand800, LgaColors.brand900],
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x26002B5F),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  details.destination,
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 24,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x26FFFFFF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  Formatters.countdown(details.travelStartDate),
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            details.packageTitle,
            style: const TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 14,
              height: 1.4,
              color: Color(0xCCFFFFFF),
            ),
          ),
          const SizedBox(height: 14),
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
                  Formatters.dateRange(
                    details.travelStartDate,
                    details.travelEndDate,
                  ),
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              const Icon(
                Icons.group_outlined,
                size: 16,
                color: Color(0xB3FFFFFF),
              ),
              const SizedBox(width: 6),
              Text(
                '${details.travelersCount}',
                style: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusBadge(
                visual: reservationStatusVisual(details.status),
                icon: Icons.check_circle_outline_rounded,
              ),
              StatusBadge(
                visual: paymentStatusVisual(details.paymentStatus),
                icon: Icons.payments_outlined,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                Formatters.currency(details.totalAmount, details.currency),
                style: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Text(
                'Reserva ${details.code}',
                style: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 11,
                  color: Color(0x99FFFFFF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ItineraryTab extends StatelessWidget {
  const _ItineraryTab({required this.details});

  final CustomerReservationDetails details;

  @override
  Widget build(BuildContext context) {
    if (details.items.isEmpty) {
      return const _EmptySection(
        icon: Icons.timeline_rounded,
        title: 'Roteiro em preparação',
        message: 'Os serviços da sua viagem ainda não foram detalhados. Fale com a LGA Viagens para mais informações.',
      );
    }

    final widgets = <Widget>[];
    DateTime? currentDay;
    var hasHeader = false;
    var dayIndex = 0;

    for (final item in details.items) {
      final day = item.startAt == null
          ? null
          : Formatters.dateOnly(item.startAt!);

      if (!hasHeader || currentDay != day) {
        if (widgets.isNotEmpty) {
          widgets.add(const SizedBox(height: 20));
        }

        currentDay = day;
        hasHeader = true;

        if (day != null) {
          dayIndex =
              day
                  .difference(Formatters.dateOnly(details.travelStartDate))
                  .inDays +
              1;
        }

        widgets.add(
          _DayHeader(date: day, dayIndex: day == null ? null : dayIndex),
        );
        widgets.add(const SizedBox(height: 12));
      }

      widgets.add(_ItineraryItemCard(item: item));
      widgets.add(const SizedBox(height: 12));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: widgets,
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.date, required this.dayIndex});

  final DateTime? date;
  final int? dayIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: LgaColors.brand800,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            dayIndex == null ? '—' : dayIndex!.toString().padLeft(2, '0'),
            style: const TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date == null ? 'Sem data definida' : Formatters.longDate(date!),
                style: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: LgaColors.neutral900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                dayIndex == null
                    ? 'Consulte os detalhes do serviço'
                    : 'Dia $dayIndex da viagem',
                style: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 12,
                  color: LgaColors.neutral500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ItineraryItemCard extends StatelessWidget {
  const _ItineraryItemCard({required this.item});

  final CustomerReservationItem item;

  @override
  Widget build(BuildContext context) {
    final description = item.description?.trim();
    final hasDescription = description != null && description.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: LgaColors.brand50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    itemTypeIcon(item.type),
                    size: 21,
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
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: LgaColors.neutral500,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              Formatters.timeRange(item.startAt!, item.endAt),
                              style: const TextStyle(
                                fontFamily: 'Funnel Sans',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: LgaColors.neutral600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (item.supplierName != null) ...[
              const SizedBox(height: 12),
              _MetaRow(icon: Icons.business_rounded, text: item.supplierName!),
            ],
            if (item.location != null) ...[
              const SizedBox(height: 6),
              _MetaRow(icon: Icons.place_outlined, text: item.location!),
            ],
            if (hasDescription) ...[
              const SizedBox(height: 10),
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
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.text});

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

class _VouchersTab extends StatelessWidget {
  const _VouchersTab({required this.vouchers, required this.onOpenVoucher});

  final List<CustomerVoucher> vouchers;
  final Future<void> Function(CustomerVoucher voucher) onOpenVoucher;

  @override
  Widget build(BuildContext context) {
    if (vouchers.isEmpty) {
      return const _EmptySection(
        icon: Icons.confirmation_number_outlined,
        title: 'Nenhum voucher disponível',
        message: 'Os vouchers são emitidos após a confirmação dos serviços da viagem.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      itemCount: vouchers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final voucher = vouchers[index];

        return _VoucherCard(
          voucher: voucher,
          onTap: () => onOpenVoucher(voucher),
        );
      },
    );
  }
}

class _VoucherCard extends StatelessWidget {
  const _VoucherCard({required this.voucher, required this.onTap});

  final CustomerVoucher voucher;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: LgaColors.brand50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      voucherTypeIcon(voucher.type),
                      size: 22,
                      color: LgaColors.brand600,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          voucherTypeLabel(voucher.type).toUpperCase(),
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
                          voucher.code,
                          style: const TextStyle(
                            fontFamily: 'Funnel Sans',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: LgaColors.neutral900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(visual: voucherStatusVisual(voucher.status)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.event_available_outlined,
                    size: 15,
                    color: LgaColors.neutral400,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${Formatters.shortDate(voucher.validFrom)} — '
                      '${Formatters.shortDate(voucher.validUntil)}',
                      style: const TextStyle(
                        fontFamily: 'Funnel Sans',
                        fontSize: 12,
                        color: LgaColors.neutral600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: LgaColors.neutral400,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactsTab extends StatelessWidget {
  const _ContactsTab({required this.contacts});

  final List<CustomerUsefulContact> contacts;

  @override
  Widget build(BuildContext context) {
    final visibleContacts = contacts.where((c) => c.isVisibleToClient).toList();

    if (visibleContacts.isEmpty) {
      return const _EmptySection(
        icon: Icons.contacts_rounded,
        title: 'Nenhum contato disponível',
        message:
            'Os contatos úteis serão adicionados pela equipe da LGA Viagens.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      itemCount: visibleContacts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final contact = visibleContacts[index];
        return _ContactCard(contact: contact);
      },
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact});

  final CustomerUsefulContact contact;

  @override
  Widget build(BuildContext context) {
    final typeIcon = _getContactTypeIcon(contact.type);
    final typeLabel = _getContactTypeLabel(contact.type);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: LgaColors.brand50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(typeIcon, size: 22, color: LgaColors.brand600),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        typeLabel,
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
                        contact.name,
                        style: const TextStyle(
                          fontFamily: 'Funnel Sans',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: LgaColors.neutral900,
                        ),
                      ),
                      if (contact.role != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          contact.role!,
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
            if (contact.phone != null ||
                contact.whatsApp != null ||
                contact.email != null) ...[
              const SizedBox(height: 12),
              if (contact.whatsApp != null)
                _ContactActionRow(
                  icon: Icons.chat_rounded,
                  label: 'WhatsApp',
                  value: contact.whatsApp!,
                  onTap: () => _launchWhatsApp(contact.whatsApp!),
                ),
              if (contact.phone != null)
                _ContactActionRow(
                  icon: Icons.phone_rounded,
                  label: 'Telefone',
                  value: contact.phone!,
                  onTap: () => _launchPhone(contact.phone!),
                ),
              if (contact.email != null)
                _ContactActionRow(
                  icon: Icons.email_rounded,
                  label: 'E-mail',
                  value: contact.email!,
                  onTap: () => _launchEmail(contact.email!),
                ),
            ],
            if (contact.notes != null && contact.notes!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                contact.notes!,
                style: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 13,
                  height: 1.5,
                  color: LgaColors.neutral600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getContactTypeIcon(String type) {
    switch (type) {
      case 'AgencyWhatsApp':
        return Icons.chat_rounded;
      case 'Guide':
        return Icons.person_rounded;
      case 'Hotel':
        return Icons.hotel_rounded;
      case 'Driver':
        return Icons.directions_car_rounded;
      case 'LocalOperator':
        return Icons.business_rounded;
      case 'Emergency':
        return Icons.emergency_rounded;
      default:
        return Icons.contacts_rounded;
    }
  }

  String _getContactTypeLabel(String type) {
    switch (type) {
      case 'AgencyWhatsApp':
        return 'WhatsApp da Agência';
      case 'Guide':
        return 'Guia';
      case 'Hotel':
        return 'Hotel';
      case 'Driver':
        return 'Motorista';
      case 'LocalOperator':
        return 'Operador Local';
      case 'Emergency':
        return 'Emergência';
      default:
        return 'Outro';
    }
  }

  Future<void> _launchWhatsApp(String number) async {
    final uri = Uri.parse('https://wa.me/$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchPhone(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _ContactActionRow extends StatelessWidget {
  const _ContactActionRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 16, color: LgaColors.brand600),
            const SizedBox(width: 8),
            Text(
              '$label: ',
              style: const TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: LgaColors.neutral600,
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 12,
                  color: LgaColors.neutral800,
                ),
              ),
            ),
            Icon(
              Icons.open_in_new_rounded,
              size: 14,
              color: LgaColors.neutral400,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: LgaColors.brand50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 30, color: LgaColors.brand600),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: LgaColors.neutral900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 13,
                    height: 1.45,
                    color: LgaColors.neutral500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: LgaColors.neutral400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Não foi possível carregar a viagem',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: LgaColors.neutral900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 13,
                height: 1.45,
                color: LgaColors.neutral500,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
