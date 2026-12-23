import 'json_helpers.dart';

class PackageFull {
  const PackageFull({
    required this.package,
    required this.items,
    required this.imageUrls,
    required this.vouchers,
    required this.contacts,
    required this.documents,
    required this.syncMeta,
  });

  factory PackageFull.fromJson(Map<String, dynamic> json) {
    return PackageFull(
      package: PackageInfo.fromJson(asJsonMap(json['package'])),
      items: asJsonMapList(json['items'])
          .map(PackageItem.fromJson)
          .toList(growable: false),
      imageUrls: _asStringList(json['imageUrls']),
      vouchers: asJsonMapList(json['vouchers'])
          .map(PackageVoucher.fromJson)
          .toList(growable: false),
      contacts: asJsonMapList(json['contacts'])
          .map(PackageContact.fromJson)
          .toList(growable: false),
      documents: asJsonMapList(json['documents'])
          .map(PackageDocument.fromJson)
          .toList(growable: false),
      syncMeta: PackageSyncMeta.fromJson(asJsonMap(json['syncMeta'])),
    );
  }

  final PackageInfo package;
  final List<PackageItem> items;
  final List<String> imageUrls;
  final List<PackageVoucher> vouchers;
  final List<PackageContact> contacts;
  final List<PackageDocument> documents;
  final PackageSyncMeta syncMeta;
}

class PackageInfo {
  const PackageInfo({
    required this.id,
    required this.code,
    required this.title,
    required this.slug,
    required this.destination,
    required this.country,
    required this.startDate,
    required this.endDate,
    required this.basePrice,
    required this.currency,
    required this.capacity,
    required this.status,
    this.description,
    this.coverImageUrl,
  });

  factory PackageInfo.fromJson(Map<String, dynamic> json) {
    return PackageInfo(
      id: asRequiredString(json['id']),
      code: asRequiredString(json['code']),
      title: asRequiredString(json['title']),
      slug: asRequiredString(json['slug']),
      description: asString(json['description']),
      destination: asRequiredString(json['destination']),
      country: asRequiredString(json['country']),
      startDate: asDate(json['startDate']),
      endDate: asDate(json['endDate']),
      basePrice: asDouble(json['basePrice']),
      currency: asRequiredString(json['currency']),
      capacity: asInt(json['capacity']),
      status: asRequiredString(json['status']),
      coverImageUrl: asString(json['coverImageUrl']),
    );
  }

  final String id;
  final String code;
  final String title;
  final String slug;
  final String? description;
  final String destination;
  final String country;
  final DateTime startDate;
  final DateTime endDate;
  final double basePrice;
  final String currency;
  final int capacity;
  final String status;
  final String? coverImageUrl;
}

class PackageItem {
  const PackageItem({
    required this.id,
    required this.type,
    required this.title,
    required this.sortOrder,
    required this.isIncluded,
    required this.isVisibleToClient,
    this.description,
    this.startAt,
    this.endAt,
    this.location,
    this.confirmationCode,
    this.price,
    this.currency,
    this.voucherStorageKey,
    this.voucherFileName,
  });

  factory PackageItem.fromJson(Map<String, dynamic> json) {
    return PackageItem(
      id: asRequiredString(json['id']),
      type: asRequiredString(json['type']),
      title: asRequiredString(json['title']),
      description: asString(json['description']),
      startAt: asDateOrNull(json['startAt']),
      endAt: asDateOrNull(json['endAt']),
      location: asString(json['location']),
      confirmationCode: asString(json['confirmationCode']),
      sortOrder: asInt(json['sortOrder']),
      price: json['price'] == null ? null : asDouble(json['price']),
      currency: asString(json['currency']),
      isIncluded: asBool(json['isIncluded']),
      isVisibleToClient: asBool(json['isVisibleToClient']),
      voucherStorageKey: asString(json['voucherStorageKey']),
      voucherFileName: asString(json['voucherFileName']),
    );
  }

  final String id;
  final String type;
  final String title;
  final String? description;
  final DateTime? startAt;
  final DateTime? endAt;
  final String? location;
  final String? confirmationCode;
  final int sortOrder;
  final double? price;
  final String? currency;
  final bool isIncluded;
  final bool isVisibleToClient;
  final String? voucherStorageKey;
  final String? voucherFileName;
}

class PackageVoucher {
  const PackageVoucher({
    required this.type,
    required this.code,
    required this.qrPayload,
    this.reservationItemId,
    this.packageItemId,
    this.validFrom,
    this.validUntil,
    this.snapshotJson,
  });

  factory PackageVoucher.fromJson(Map<String, dynamic> json) {
    return PackageVoucher(
      reservationItemId: asString(json['reservationItemId']),
      packageItemId: asString(json['packageItemId']),
      type: asRequiredString(json['type']),
      code: asRequiredString(json['code']),
      qrPayload: asRequiredString(json['qrPayload']),
      validFrom: asDateOrNull(json['validFrom']),
      validUntil: asDateOrNull(json['validUntil']),
      snapshotJson: asString(json['snapshotJson']),
    );
  }

  final String? reservationItemId;
  final String? packageItemId;
  final String type;
  final String code;
  final String qrPayload;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final String? snapshotJson;
}

class PackageContact {
  const PackageContact({
    required this.id,
    required this.name,
    required this.type,
    required this.sortOrder,
    required this.isVisibleToClient,
    this.role,
    this.phone,
    this.email,
    this.whatsApp,
    this.notes,
  });

  factory PackageContact.fromJson(Map<String, dynamic> json) {
    return PackageContact(
      id: asRequiredString(json['id']),
      name: asRequiredString(json['name']),
      role: asString(json['role']),
      phone: asString(json['phone']),
      email: asString(json['email']),
      whatsApp: asString(json['whatsApp']),
      notes: asString(json['notes']),
      type: asRequiredString(json['type']),
      sortOrder: asInt(json['sortOrder']),
      isVisibleToClient: asBool(json['isVisibleToClient']),
    );
  }

  final String id;
  final String name;
  final String? role;
  final String? phone;
  final String? email;
  final String? whatsApp;
  final String? notes;
  final String type;
  final int sortOrder;
  final bool isVisibleToClient;
}

class PackageDocument {
  const PackageDocument({
    required this.id,
    required this.title,
    required this.url,
    required this.mimeType,
    required this.sizeBytes,
  });

  factory PackageDocument.fromJson(Map<String, dynamic> json) {
    return PackageDocument(
      id: asRequiredString(json['id']),
      title: asRequiredString(json['title']),
      url: asRequiredString(json['url']),
      mimeType: asRequiredString(json['mimeType']),
      sizeBytes: asInt(json['sizeBytes']),
    );
  }

  final String id;
  final String title;
  final String url;
  final String mimeType;
  final int sizeBytes;
}

class PackageSyncMeta {
  const PackageSyncMeta({
    required this.version,
    required this.etag,
    this.expiresAt,
    this.lastModified,
  });

  factory PackageSyncMeta.fromJson(Map<String, dynamic> json) {
    return PackageSyncMeta(
      version: asInt(json['version']),
      etag: asRequiredString(json['etag']),
      expiresAt: asDateOrNull(json['expiresAt']),
      lastModified: asDateOrNull(json['lastModified']),
    );
  }

  final int version;
  final String etag;
  final DateTime? expiresAt;
  final DateTime? lastModified;
}

class PackageSyncStatus {
  const PackageSyncStatus({
    required this.serverVersion,
    required this.etag,
    required this.hasUpdates,
    this.expiresAt,
    this.lastModified,
  });

  factory PackageSyncStatus.fromJson(Map<String, dynamic> json) {
    return PackageSyncStatus(
      serverVersion: asInt(json['serverVersion']),
      etag: asRequiredString(json['etag']),
      expiresAt: asDateOrNull(json['expiresAt']),
      hasUpdates: asBool(json['hasUpdates']),
      lastModified: asDateOrNull(json['lastModified']),
    );
  }

  final int serverVersion;
  final String etag;
  final DateTime? expiresAt;
  final bool hasUpdates;
  final DateTime? lastModified;
}

List<String> _asStringList(Object? value) {
  if (value is List) {
    return value
        .map((item) => asString(item))
        .whereType<String>()
        .toList(growable: false);
  }

  return const <String>[];
}
