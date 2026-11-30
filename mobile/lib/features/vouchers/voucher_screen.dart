import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screen_brightness/screen_brightness.dart';

import '../../core/theme/lga_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/customer_voucher.dart';

class VoucherScreen extends StatefulWidget {
  const VoucherScreen({super.key, required this.voucher, this.offline = false});

  final CustomerVoucher voucher;
  final bool offline;

  @override
  State<VoucherScreen> createState() => _VoucherScreenState();
}

class _VoucherScreenState extends State<VoucherScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(_boostBrightness());
  }

  @override
  void dispose() {
    unawaited(_resetBrightness());
    super.dispose();
  }

  Future<void> _boostBrightness() async {
    try {
      await ScreenBrightness.instance.setApplicationScreenBrightness(1);
    } catch (_) {
      return;
    }
  }

  Future<void> _resetBrightness() async {
    try {
      await ScreenBrightness.instance.resetApplicationScreenBrightness();
    } catch (_) {
      return;
    }
  }

  Future<void> _openFullScreenQr() {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _QrFullScreenPage(voucher: widget.voucher),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final voucher = widget.voucher;

    return Scaffold(
      backgroundColor: LgaColors.neutral50,
      appBar: AppBar(
        title: const Text('Voucher'),
        actions: const [SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            if (widget.offline) const OfflineBanner(),
            _VoucherHeading(voucher: voucher),
            const SizedBox(height: 16),
            _QrCard(voucher: voucher, onExpand: _openFullScreenQr),
            const SizedBox(height: 12),
            const Text(
              'Toque no QR Code para ampliar. O brilho da tela foi ajustado para facilitar a leitura no embarque.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 12,
                height: 1.45,
                color: LgaColors.neutral500,
              ),
            ),
            const SizedBox(height: 20),
            _VoucherDetailsCard(voucher: voucher),
            if (voucher.instructions != null) ...[
              const SizedBox(height: 16),
              _InstructionsCard(instructions: voucher.instructions!),
            ],
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _openFullScreenQr,
              icon: const Icon(Icons.fullscreen_rounded, size: 20),
              label: const Text('Ampliar QR Code'),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoucherHeading extends StatelessWidget {
  const _VoucherHeading({required this.voucher});

  final CustomerVoucher voucher;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                voucherTypeLabel(voucher.type),
                style: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: LgaColors.neutral900,
                ),
              ),
            ),
            StatusBadge(visual: voucherStatusVisual(voucher.status)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          voucher.code,
          style: const TextStyle(
            fontFamily: 'Funnel Sans',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: LgaColors.brand700,
          ),
        ),
        if (voucher.itemTitle != null) ...[
          const SizedBox(height: 10),
          Text(
            voucher.itemTitle!,
            style: const TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 14,
              height: 1.45,
              color: LgaColors.neutral600,
            ),
          ),
        ],
      ],
    );
  }
}

class _QrCard extends StatelessWidget {
  const _QrCard({required this.voucher, required this.onExpand});

  final CustomerVoucher voucher;
  final Future<void> Function() onExpand;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: LgaColors.neutral200),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F001B3D),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final size = (constraints.maxWidth - 8)
                  .clamp(180.0, 340.0)
                  .toDouble();

              return GestureDetector(
                onTap: onExpand,
                child: QrImageView(
                  data: voucher.qrPayload,
                  version: QrVersions.auto,
                  size: size,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Colors.black,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Colors.black,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          const Text(
            'Apresente este QR Code no atendimento',
            style: TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: LgaColors.neutral700,
            ),
          ),
        ],
      ),
    );
  }
}

class _VoucherDetailsCard extends StatelessWidget {
  const _VoucherDetailsCard({required this.voucher});

  final CustomerVoucher voucher;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dados do voucher',
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: LgaColors.neutral900,
              ),
            ),
            const SizedBox(height: 14),
            _InfoRow(
              icon: Icons.business_rounded,
              label: 'Fornecedor',
              value: voucher.supplierName ?? 'Não informado',
            ),
            _InfoRow(
              icon: Icons.place_outlined,
              label: 'Local',
              value: voucher.location ?? 'Não informado',
            ),
            _InfoRow(
              icon: Icons.event_available_outlined,
              label: 'Validade',
              value:
                  '${Formatters.shortDate(voucher.validFrom)} — ${Formatters.shortDate(voucher.validUntil)}',
            ),
            _InfoRow(
              icon: Icons.schedule_rounded,
              label: 'Horário de início',
              value: Formatters.dateTime(voucher.validFrom),
            ),
            if (voucher.reservationCode != null)
              _InfoRow(
                icon: Icons.receipt_long_outlined,
                label: 'Reserva',
                value: voucher.reservationCode!,
              ),
            if (voucher.usedAt != null)
              _InfoRow(
                icon: Icons.check_circle_outline_rounded,
                label: 'Utilizado em',
                value: Formatters.dateTime(voucher.usedAt!),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: LgaColors.neutral400),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: LgaColors.neutral500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                    color: LgaColors.neutral800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InstructionsCard extends StatelessWidget {
  const _InstructionsCard({required this.instructions});

  final String instructions;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LgaColors.brand50,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LgaColors.brand100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: LgaColors.brand700,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Instruções de uso',
                  style: TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: LgaColors.brand800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  instructions,
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 13,
                    height: 1.5,
                    color: LgaColors.brand900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QrFullScreenPage extends StatelessWidget {
  const _QrFullScreenPage({required this.voucher});

  final CustomerVoucher voucher;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(voucher.code),
        actions: const [SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = (constraints.biggest.shortestSide - 48)
                .clamp(200.0, 480.0)
                .toDouble();

            return Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: QrImageView(
                    data: voucher.qrPayload,
                    version: QrVersions.auto,
                    size: side,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Colors.black,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
