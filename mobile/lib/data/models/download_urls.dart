import 'json_helpers.dart';

class DownloadUrls {
  const DownloadUrls({
    required this.packageCoverUrl,
    required this.items,
    required this.documentUrls,
  });

  factory DownloadUrls.fromJson(Map<String, dynamic> json) {
    return DownloadUrls(
      packageCoverUrl: asRequiredString(json['packageCoverUrl']),
      items: asJsonMapList(json['items'])
          .map(ItemDownloadUrl.fromJson)
          .toList(growable: false),
      documentUrls: _asStringList(json['documentUrls']),
    );
  }

  final String packageCoverUrl;
  final List<ItemDownloadUrl> items;
  final List<String> documentUrls;
}

class ItemDownloadUrl {
  const ItemDownloadUrl({
    required this.packageItemId,
    required this.imageUrl,
    this.voucherPdfUrl,
    this.documentUrl,
  });

  factory ItemDownloadUrl.fromJson(Map<String, dynamic> json) {
    return ItemDownloadUrl(
      packageItemId: asRequiredString(json['packageItemId']),
      imageUrl: asRequiredString(json['imageUrl']),
      voucherPdfUrl: asString(json['voucherPdfUrl']),
      documentUrl: asString(json['documentUrl']),
    );
  }

  final String packageItemId;
  final String imageUrl;
  final String? voucherPdfUrl;
  final String? documentUrl;
}

List<String> _asStringList(Object? value) {
  if (value is List) {
    return value
        .map((item) => asString(item))
        .whereType<String>()
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  return const <String>[];
}
