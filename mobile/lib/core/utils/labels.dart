import 'package:material_ui/material_ui.dart';

import '../theme/lga_colors.dart';

class StatusVisual {
  const StatusVisual({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;
}

String itemTypeLabel(String type) {
  return switch (type) {
    'Flight' => 'Voo',
    'Hotel' => 'Hospedagem',
    'Transfer' => 'Transfer',
    'Tour' => 'Passeio',
    'Insurance' => 'Seguro',
    'Cruise' => 'Cruzeiro',
    'CarRental' => 'Aluguel de carro',
    _ => 'Outro serviço',
  };
}

IconData itemTypeIcon(String type) {
  return switch (type) {
    'Flight' => Icons.flight_takeoff_rounded,
    'Hotel' => Icons.hotel_rounded,
    'Transfer' => Icons.airport_shuttle_rounded,
    'Tour' => Icons.tour_rounded,
    'Insurance' => Icons.verified_user_rounded,
    'Cruise' => Icons.directions_boat_rounded,
    'CarRental' => Icons.directions_car_rounded,
    _ => Icons.place_rounded,
  };
}

String voucherTypeLabel(String type) {
  return switch (type) {
    'Hotel' => 'Hospedagem',
    'Transfer' => 'Transfer',
    'Tour' => 'Passeio',
    'Flight' => 'Voo',
    'Insurance' => 'Seguro',
    _ => 'Voucher',
  };
}

IconData voucherTypeIcon(String type) {
  return switch (type) {
    'Hotel' => Icons.hotel_rounded,
    'Transfer' => Icons.airport_shuttle_rounded,
    'Tour' => Icons.tour_rounded,
    'Flight' => Icons.flight_takeoff_rounded,
    'Insurance' => Icons.verified_user_rounded,
    _ => Icons.confirmation_number_outlined,
  };
}

String reservationStatusLabel(String status) {
  return switch (status) {
    'Pending' => 'Pendente',
    'Confirmed' => 'Confirmada',
    'Cancelled' => 'Cancelada',
    'Completed' => 'Concluída',
    _ => status,
  };
}

String paymentStatusLabel(String status) {
  return switch (status) {
    'Pending' => 'Pagamento pendente',
    'PartiallyPaid' => 'Pagamento parcial',
    'Paid' => 'Pagamento confirmado',
    'Refunded' => 'Reembolsado',
    'Overdue' => 'Pagamento atrasado',
    _ => status,
  };
}

String voucherStatusLabel(String status) {
  return switch (status) {
    'Active' => 'Ativo',
    'Used' => 'Utilizado',
    'Cancelled' => 'Cancelado',
    'Expired' => 'Expirado',
    _ => status,
  };
}

StatusVisual reservationStatusVisual(String status) {
  return switch (status) {
    'Confirmed' => const StatusVisual(
      label: 'Confirmada',
      foreground: LgaColors.success,
      background: LgaColors.successBackground,
    ),
    'Cancelled' => const StatusVisual(
      label: 'Cancelada',
      foreground: LgaColors.error,
      background: LgaColors.errorBackground,
    ),
    'Completed' => const StatusVisual(
      label: 'Concluída',
      foreground: LgaColors.archived,
      background: LgaColors.archivedBackground,
    ),
    _ => const StatusVisual(
      label: 'Pendente',
      foreground: LgaColors.warning,
      background: LgaColors.warningBackground,
    ),
  };
}

StatusVisual paymentStatusVisual(String status) {
  return switch (status) {
    'Paid' => const StatusVisual(
      label: 'Pagamento confirmado',
      foreground: LgaColors.success,
      background: LgaColors.successBackground,
    ),
    'Refunded' => const StatusVisual(
      label: 'Reembolsado',
      foreground: LgaColors.archived,
      background: LgaColors.archivedBackground,
    ),
    'Overdue' => const StatusVisual(
      label: 'Pagamento atrasado',
      foreground: LgaColors.error,
      background: LgaColors.errorBackground,
    ),
    _ => const StatusVisual(
      label: 'Pagamento pendente',
      foreground: LgaColors.warning,
      background: LgaColors.warningBackground,
    ),
  };
}

StatusVisual voucherStatusVisual(String status) {
  return switch (status) {
    'Active' => const StatusVisual(
      label: 'Ativo',
      foreground: LgaColors.success,
      background: LgaColors.successBackground,
    ),
    'Used' => const StatusVisual(
      label: 'Utilizado',
      foreground: LgaColors.neutral700,
      background: LgaColors.neutral100,
    ),
    'Cancelled' => const StatusVisual(
      label: 'Cancelado',
      foreground: LgaColors.error,
      background: LgaColors.errorBackground,
    ),
    _ => const StatusVisual(
      label: 'Expirado',
      foreground: LgaColors.archived,
      background: LgaColors.archivedBackground,
    ),
  };
}
