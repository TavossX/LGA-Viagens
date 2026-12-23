import 'package:flutter_test/flutter_test.dart';
import 'package:lga_viagens/data/models/download_urls.dart';

void main() {
  test('DownloadUrls.fromJson lê capa, itens e documentos', () {
    final urls = DownloadUrls.fromJson(<String, dynamic>{
      'packageCoverUrl': 'https://cdn/cover.jpg?sig=1',
      'items': <dynamic>[
        <String, dynamic>{
          'packageItemId': 'item-1',
          'imageUrl': 'https://cdn/item1.jpg',
          'voucherPdfUrl': 'https://cdn/voucher1.pdf',
          'documentUrl': null,
        },
        <String, dynamic>{
          'packageItemId': 'item-2',
          'imageUrl': 'https://cdn/item2.png',
          'voucherPdfUrl': null,
          'documentUrl': 'https://cdn/doc2.pdf',
        },
      ],
      'documentUrls': <dynamic>['https://cdn/geral.pdf'],
    });

    expect(urls.packageCoverUrl, 'https://cdn/cover.jpg?sig=1');
    expect(urls.items, hasLength(2));
    expect(urls.items.first.packageItemId, 'item-1');
    expect(urls.items.first.voucherPdfUrl, 'https://cdn/voucher1.pdf');
    expect(urls.items.first.documentUrl, isNull);
    expect(urls.items[1].documentUrl, 'https://cdn/doc2.pdf');
    expect(urls.documentUrls, hasLength(1));
  });
}
