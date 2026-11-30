import 'package:flutter_test/flutter_test.dart';
import 'package:lga_viagens/data/models/customer_reservation.dart';

void main() {
  test('CustomerReservation.fromJson lê os dados da listagem', () {
    final reservation = CustomerReservation.fromJson(<String, dynamic>{
      'id': 'res-1',
      'code': 'RSV-261201-1234',
      'travelPackageId': 'pkg-1',
      'packageTitle': 'Lisboa Encantadora',
      'destination': 'Lisboa',
      'country': 'Portugal',
      'travelStartDate': '2026-12-10',
      'travelEndDate': '2026-12-16',
      'status': 'Confirmed',
      'paymentStatus': 'Paid',
      'totalAmount': 4350.0,
      'discountAmount': 0.0,
      'currency': 'BRL',
      'travelersCount': 2,
      'voucherCount': 3,
      'reservationDate': '2026-11-19T12:00:00Z',
      'confirmedAt': '2026-11-19T12:30:00Z',
    });

    expect(reservation.code, 'RSV-261201-1234');
    expect(reservation.status, 'Confirmed');
    expect(reservation.voucherCount, 3);
    expect(reservation.travelStartDate, DateTime(2026, 12, 10));
  });

  test('CustomerReservationDetails.fromJson lê itens e vouchers', () {
    final details = CustomerReservationDetails.fromJson(<String, dynamic>{
      'id': 'res-1',
      'code': 'RSV-261201-1234',
      'travelPackageId': 'pkg-1',
      'packageTitle': 'Lisboa Encantadora',
      'destination': 'Lisboa',
      'country': 'Portugal',
      'travelStartDate': '2026-12-10',
      'travelEndDate': '2026-12-16',
      'status': 'Confirmed',
      'paymentStatus': 'Paid',
      'totalAmount': 4350.0,
      'discountAmount': 0.0,
      'currency': 'BRL',
      'travelersCount': 2,
      'reservationDate': '2026-11-19T12:00:00Z',
      'travelers': <dynamic>[
        <String, dynamic>{
          'id': 'traveler-1',
          'fullName': 'Cliente Demonstração',
          'type': 'Adult',
          'isPrimary': true,
        },
      ],
      'items': <dynamic>[
        <String, dynamic>{
          'id': 'item-1',
          'type': 'Hotel',
          'title': 'Hospedagem no Hotel Avenida Palace',
          'startAt': '2026-12-10T15:00:00+01:00',
          'endAt': '2026-12-16T11:00:00+01:00',
          'sortOrder': 1,
          'unitPrice': 3200.0,
          'quantity': 1,
          'totalAmount': 3200.0,
        },
      ],
      'vouchers': <dynamic>[
        <String, dynamic>{
          'id': 'voucher-1',
          'code': 'VCH-HOTEL-0001',
          'type': 'Hotel',
          'status': 'Active',
          'qrPayload': '{"code":"VCH-HOTEL-0001"}',
          'validFrom': '2026-12-10T15:00:00+01:00',
          'validUntil': '2026-12-16T11:00:00+01:00',
          'issuedAt': '2026-11-19T12:00:00Z',
        },
      ],
    });

    expect(details.travelers, hasLength(1));
    expect(details.items, hasLength(1));
    expect(details.vouchers, hasLength(1));
    expect(details.items.first.type, 'Hotel');
    expect(details.vouchers.first.code, 'VCH-HOTEL-0001');
  });
}
