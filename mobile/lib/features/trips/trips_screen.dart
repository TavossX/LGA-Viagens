import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/config/legal_links.dart';
import '../../core/connectivity/connectivity_monitor.dart';
import '../../core/theme/lga_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/lga_logo.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/customer_reservation.dart';
import '../../data/remote/api_client.dart';
import '../../data/local/offline_file_manager.dart';
import '../../data/repositories/package_repository.dart';
import '../../data/repositories/reservation_repository.dart';
import '../../data/repositories/sync_service.dart';
import '../auth/auth_controller.dart';
import '../offline/offline_storage_screen.dart';
import 'trip_details_screen.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({
    super.key,
    required this.auth,
    required this.repository,
    required this.packageRepository,
    required this.syncService,
    required this.fileManager,
  });

  final AuthController auth;
  final ReservationRepository repository;
  final PackageRepository packageRepository;
  final SyncService syncService;
  final OfflineFileManager fileManager;

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  List<CustomerReservation> _reservations = const <CustomerReservation>[];
  bool _loading = true;
  bool _offline = false;
  String? _error;

  late final ConnectivityMonitor _connectivity;

  @override
  void initState() {
    super.initState();
    _connectivity = ConnectivityMonitor();
    unawaited(_load());
  }

  @override
  void dispose() {
    _connectivity.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!_loading) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final result = await widget.repository.fetchReservations();

      if (!mounted) {
        return;
      }

      setState(() {
        _reservations = result.data;
        _offline = result.fromCache;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loading = false;
        _error = error.message;
      });
    }
  }

  Future<void> _openLegal(Uri uri) async {
    final opened = await LegalLinks.open(uri);

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível abrir o link. Acesse: $uri')),
      );
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir minha conta?'),
          content: const SingleChildScrollView(
            child: Text(
              'Esta ação é permanente. Seus dados de cadastro serão anonimizados e '
              'você perderá o acesso ao aplicativo. Registros financeiros e fiscais '
              'são mantidos pelo prazo legal, conforme a Política de Privacidade. '
              'Deseja continuar?',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: LgaColors.error),
              child: const Text('Excluir conta'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    final success = await widget.auth.deleteAccount();

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.auth.error ?? 'Não foi possível excluir sua conta.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sair da conta?'),
          content: const Text(
            'Você precisará entrar novamente para acessar suas viagens.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await widget.auth.logout();
    }
  }

  Future<void> _openReservation(CustomerReservation reservation) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TripDetailsScreen(
          reservation: reservation,
          repository: widget.repository,
          packageRepository: widget.packageRepository,
          syncService: widget.syncService,
          fileManager: widget.fileManager,
        ),
      ),
    );
  }

  Future<void> _openOfflineStorage() {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => OfflineStorageScreen(
          packageRepository: widget.packageRepository,
          fileManager: widget.fileManager,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const LgaLogo(height: 28),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            tooltip: 'Atualizar viagens',
            icon: const Icon(Icons.refresh_rounded),
          ),
          PopupMenuButton<String>(
            tooltip: 'Mais opções',
            onSelected: (value) async {
              switch (value) {
                case 'offline':
                  await _openOfflineStorage();
                  break;
                case 'privacy':
                  await _openLegal(LegalLinks.privacyPolicy);
                  break;
                case 'terms':
                  await _openLegal(LegalLinks.termsOfUse);
                  break;
                case 'cookies':
                  await _openLegal(LegalLinks.cookies);
                  break;
                case 'refund':
                  await _openLegal(LegalLinks.refund);
                  break;
                case 'accessibility':
                  await _openLegal(LegalLinks.accessibility);
                  break;
                case 'delete':
                  await _confirmDeleteAccount();
                  break;
              }
            },
            itemBuilder: (context) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'offline',
                child: Text('Conteúdo offline'),
              ),
              PopupMenuItem<String>(
                value: 'privacy',
                child: Text('Política de Privacidade'),
              ),
              PopupMenuItem<String>(
                value: 'terms',
                child: Text('Termos de Uso'),
              ),
              PopupMenuItem<String>(value: 'cookies', child: Text('Cookies')),
              PopupMenuItem<String>(
                value: 'refund',
                child: Text('Cancelamento e Reembolso'),
              ),
              PopupMenuItem<String>(
                value: 'accessibility',
                child: Text('Acessibilidade'),
              ),
              PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text(
                  'Excluir minha conta',
                  style: TextStyle(color: LgaColors.error),
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: _confirmLogout,
            tooltip: 'Sair',
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            ListenableBuilder(
              listenable: _connectivity,
              builder: (context, _) {
                if (_offline || !_connectivity.isOnline) {
                  return const OfflineBanner();
                }

                return const SizedBox.shrink();
              },
            ),
            _GreetingHeader(name: widget.auth.user?.displayName ?? 'Viajante'),
            const SizedBox(height: 24),
            if (_loading)
              const _LoadingCard()
            else if (_error != null)
              _ErrorCard(message: _error!, onRetry: _load)
            else if (_reservations.isEmpty)
              const _EmptyTrips()
            else
              ..._buildSections(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSections() {
    final today = Formatters.dateOnly(DateTime.now());
    final upcoming = <CustomerReservation>[];
    final history = <CustomerReservation>[];

    for (final reservation in _reservations) {
      final start = Formatters.dateOnly(reservation.travelStartDate);

      if (start.isBefore(today)) {
        history.add(reservation);
      } else {
        upcoming.add(reservation);
      }
    }

    final widgets = <Widget>[];

    if (upcoming.isNotEmpty) {
      widgets.add(
        _SectionTitle(title: 'Próximas viagens', count: upcoming.length),
      );
      widgets.add(const SizedBox(height: 12));

      for (final reservation in upcoming) {
        widgets.add(
          _TripCard(
            reservation: reservation,
            onTap: () => _openReservation(reservation),
          ),
        );
        widgets.add(const SizedBox(height: 12));
      }
    }

    if (history.isNotEmpty) {
      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: 16));
      }

      widgets.add(_SectionTitle(title: 'Histórico', count: history.length));
      widgets.add(const SizedBox(height: 12));

      for (final reservation in history) {
        widgets.add(
          _TripCard(
            reservation: reservation,
            onTap: () => _openReservation(reservation),
          ),
        );
        widgets.add(const SizedBox(height: 12));
      }
    }

    return widgets;
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final firstName = name.trim().split(' ').first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Olá, $firstName',
          style: const TextStyle(
            fontFamily: 'Funnel Sans',
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: LgaColors.neutral900,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Acompanhe suas viagens e acesse seus vouchers.',
          style: TextStyle(
            fontFamily: 'Funnel Sans',
            fontSize: 14,
            height: 1.45,
            color: LgaColors.neutral500,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: LgaColors.neutral900,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: LgaColors.brand50,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: LgaColors.brand700,
            ),
          ),
        ),
      ],
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.reservation, required this.onTap});

  final CustomerReservation reservation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final start = Formatters.dateOnly(reservation.travelStartDate);
    final isUpcoming = !start.isBefore(Formatters.dateOnly(DateTime.now()));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(
                    visual: reservationStatusVisual(reservation.status),
                  ),
                  _CountdownPill(
                    label: Formatters.countdown(reservation.travelStartDate),
                    highlight: isUpcoming,
                  ),
                  if (reservation.paymentStatus == 'Paid')
                    StatusBadge(
                      visual: paymentStatusVisual(reservation.paymentStatus),
                      icon: Icons.verified_rounded,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                reservation.packageTitle,
                style: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 18,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: LgaColors.neutral900,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.place_outlined,
                    size: 16,
                    color: LgaColors.neutral500,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${reservation.destination}, ${reservation.country}',
                      style: const TextStyle(
                        fontFamily: 'Funnel Sans',
                        fontSize: 13,
                        color: LgaColors.neutral600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Período',
                          style: TextStyle(
                            fontFamily: 'Funnel Sans',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: LgaColors.neutral500,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          Formatters.dateRange(
                            reservation.travelStartDate,
                            reservation.travelEndDate,
                          ),
                          style: const TextStyle(
                            fontFamily: 'Funnel Sans',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: LgaColors.neutral800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Vouchers',
                        style: TextStyle(
                          fontFamily: 'Funnel Sans',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: LgaColors.neutral500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            size: 15,
                            color: LgaColors.brand600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${reservation.voucherCount}',
                            style: const TextStyle(
                              fontFamily: 'Funnel Sans',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: LgaColors.neutral800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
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

class _CountdownPill extends StatelessWidget {
  const _CountdownPill({required this.label, required this.highlight});

  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: highlight ? LgaColors.brand500 : LgaColors.neutral100,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Funnel Sans',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: highlight ? Colors.white : LgaColors.neutral600,
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        child: Column(
          children: [
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            SizedBox(height: 16),
            Text(
              'Carregando suas viagens...',
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 13,
                color: LgaColors.neutral500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: LgaColors.errorBackground,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: LgaColors.error,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Não foi possível carregar suas viagens',
              textAlign: TextAlign.center,
              style: TextStyle(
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

class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips();

  @override
  Widget build(BuildContext context) {
    return Card(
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
              child: const Icon(
                Icons.luggage_rounded,
                size: 32,
                color: LgaColors.brand600,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Nenhuma viagem por aqui ainda',
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: LgaColors.neutral900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Quando você tiver uma reserva confirmada, ela aparecerá nesta tela.',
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
