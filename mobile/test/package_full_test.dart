import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lga_viagens/data/models/package_full.dart';
import 'package:lga_viagens/data/repositories/package_repository.dart';

Map<String, dynamic> _sampleJson() {
  return <String, dynamic>{
    'package': <String, dynamic>{
      'id': 'pkg-1',
      'code': 'PKG-LIS-001',
      'title': 'Lisboa Encantadora',
      'slug': 'lisboa-encantadora',
      'description': 'Sete dias em Lisboa.',
      'destination': 'Lisboa',
      'country': 'Portugal',
      'startDate': '2026-12-10',
      'endDate': '2026-12-16',
      'basePrice': 8900.0,
      'currency': 'BRL',
      'capacity': 24,
      'status': 'Published',
      'coverImageUrl': 'packages/cover.jpg',
    },
    'items': <dynamic>[
      <String, dynamic>{
        'id': 'item-1',
        'type': 'Hotel',
        'title': 'Hospedagem',
        'sortOrder': 1,
        'price': 3200.0,
        'currency': 'BRL',
        'isIncluded': true,
        'isVisibleToClient': true,
        'startAt': '2026-12-10T15:00:00+01:00',
      },
    ],
    'imageUrls': <dynamic>['https://cdn/cover.jpg'],
    'vouchers': <dynamic>[
      <String, dynamic>{
        'reservationItemId': 'ri-1',
        'packageItemId': 'item-1',
        'type': 'Hotel',
        'code': 'VCH-HOTEL-0001',
        'qrPayload': '{"code":"VCH-HOTEL-0001"}',
        'validFrom': '2026-12-10T15:00:00+01:00',
        'validUntil': '2026-12-16T11:00:00+01:00',
        'snapshotJson': '{}',
      },
    ],
    'contacts': <dynamic>[
      <String, dynamic>{
        'id': 'c-1',
        'name': 'Recepção Hotel',
        'type': 'Hotel',
        'sortOrder': 1,
        'isVisibleToClient': true,
        'phone': '+351210000000',
      },
    ],
    'documents': <dynamic>[
      <String, dynamic>{
        'id': 'doc-1',
        'title': 'Passagem aérea',
        'url': 'https://cdn/passagem.pdf',
        'mimeType': 'application/pdf',
        'sizeBytes': 102400,
      },
    ],
    'syncMeta': <String, dynamic>{
      'version': 2,
      'etag': '"pkg-1-20261130"',
      'expiresAt': '2026-12-31T00:00:00Z',
      'lastModified': '2026-11-30T10:00:00Z',
    },
  };
}

void main() {
  test('PackageFull.fromJson lê pacote, itens, vouchers e contatos', () {
    final full = PackageFull.fromJson(_sampleJson());

    expect(full.package.title, 'Lisboa Encantadora');
    expect(full.package.basePrice, 8900.0);
    expect(full.package.startDate, DateTime(2026, 12, 10));
    expect(full.items, hasLength(1));
    expect(full.items.first.type, 'Hotel');
    expect(full.items.first.price, 3200.0);
    expect(full.imageUrls, hasLength(1));
    expect(full.vouchers.single.code, 'VCH-HOTEL-0001');
    expect(full.vouchers.single.packageItemId, 'item-1');
    expect(full.contacts.single.name, 'Recepção Hotel');
    expect(full.documents.single.title, 'Passagem aérea');
    expect(full.syncMeta.version, 2);
    expect(full.syncMeta.etag, '"pkg-1-20261130"');
    expect(full.syncMeta.expiresAt, isNotNull);
  });

  test('asDecodedJson reproduz o payload salvo offline', () {
    final decoded = asDecodedJson(jsonEncode(_sampleJson()));
    final full = PackageFull.fromJson(decoded);

    expect(full.package.code, 'PKG-LIS-001');
    expect(full.vouchers, hasLength(1));
    expect(full.contacts, hasLength(1));
  });
}
