import 'customer_voucher.dart';
import 'json_helpers.dart';

class CustomerReservation {
  const CustomerReservation({
    required this.id,
    required this.code,
    required this.travelPackageId,
    required this.packageTitle,
    required this.destination,
    required this.country,
    required this.travelStartDate,
    required this.travelEndDate,
    required this.status,
    required this.paymentStatus,
    required this.totalAmount,
    required this.discountAmount,
    required this.currency,
    required this.travelersCount,
    required this.voucherCount,
    required this.reservationDate,
    this.coverImageUrl,
    this.confirmedAt,
  });

  factory CustomerReservation.fromJson(Map<String, dynamic> json) {
    return CustomerReservation(
      id: asRequiredString(json['id']),
      code: asRequiredString(json['code']),
      travelPackageId: asRequiredString(json['travelPackageId']),
      packageTitle: asRequiredString(json['packageTitle']),
      destination: asRequiredString(json['destination']),
      country: asRequiredString(json['country']),
      travelStartDate: asDate(json['travelStartDate']),
      travelEndDate: asDate(json['travelEndDate']),
      status: asRequiredString(json['status']),
      paymentStatus: asRequiredString(json['paymentStatus']),
      totalAmount: asDouble(json['totalAmount']),
      discountAmount: asDouble(json['discountAmount']),
      currency: asRequiredString(json['currency']),
      travelersCount: asInt(json['travelersCount']),
      voucherCount: asInt(json['voucherCount']),
      coverImageUrl: asString(json['coverImageUrl']),
      reservationDate: asDate(json['reservationDate']),
      confirmedAt: asDateOrNull(json['confirmedAt']),
    );
  }

  final String id;
  final String code;
  final String travelPackageId;
  final String packageTitle;
  final String destination;
  final String country;
  final DateTime travelStartDate;
  final DateTime travelEndDate;
  final String status;
  final String paymentStatus;
  final double totalAmount;
  final double discountAmount;
  final String currency;
  final int travelersCount;
  final int voucherCount;
  final String? coverImageUrl;
  final DateTime reservationDate;
  final DateTime? confirmedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'code': code,
      'travelPackageId': travelPackageId,
      'packageTitle': packageTitle,
      'destination': destination,
      'country': country,
      'travelStartDate': travelStartDate.toIso8601String(),
      'travelEndDate': travelEndDate.toIso8601String(),
      'status': status,
      'paymentStatus': paymentStatus,
      'totalAmount': totalAmount,
      'discountAmount': discountAmount,
      'currency': currency,
      'travelersCount': travelersCount,
      'voucherCount': voucherCount,
      'coverImageUrl': coverImageUrl,
      'reservationDate': reservationDate.toIso8601String(),
      'confirmedAt': confirmedAt?.toIso8601String(),
    };
  }
}

class CustomerReservationDetails {
  const CustomerReservationDetails({
    required this.id,
    required this.code,
    required this.travelPackageId,
    required this.packageTitle,
    required this.destination,
    required this.country,
    required this.travelStartDate,
    required this.travelEndDate,
    required this.status,
    required this.paymentStatus,
    required this.totalAmount,
    required this.discountAmount,
    required this.currency,
    required this.travelersCount,
    required this.reservationDate,
    required this.travelers,
    required this.items,
    required this.vouchers,
    required this.usefulContacts,
    this.packageDescription,
    this.notes,
    this.cancellationReason,
    this.confirmedAt,
    this.cancelledAt,
    this.coverImageUrl,
  });

  factory CustomerReservationDetails.fromJson(Map<String, dynamic> json) {
    return CustomerReservationDetails(
      id: asRequiredString(json['id']),
      code: asRequiredString(json['code']),
      travelPackageId: asRequiredString(json['travelPackageId']),
      packageTitle: asRequiredString(json['packageTitle']),
      packageDescription: asString(json['packageDescription']),
      destination: asRequiredString(json['destination']),
      country: asRequiredString(json['country']),
      travelStartDate: asDate(json['travelStartDate']),
      travelEndDate: asDate(json['travelEndDate']),
      status: asRequiredString(json['status']),
      paymentStatus: asRequiredString(json['paymentStatus']),
      totalAmount: asDouble(json['totalAmount']),
      discountAmount: asDouble(json['discountAmount']),
      currency: asRequiredString(json['currency']),
      travelersCount: asInt(json['travelersCount']),
      notes: asString(json['notes']),
      cancellationReason: asString(json['cancellationReason']),
      reservationDate: asDate(json['reservationDate']),
      confirmedAt: asDateOrNull(json['confirmedAt']),
      cancelledAt: asDateOrNull(json['cancelledAt']),
      coverImageUrl: asString(json['coverImageUrl']),
      travelers: asJsonMapList(json['travelers'])
          .map(CustomerTraveler.fromJson)
          .toList(growable: false),
      items: asJsonMapList(json['items'])
          .map(CustomerReservationItem.fromJson)
          .toList(growable: false),
      vouchers: asJsonMapList(json['vouchers'])
          .map(CustomerVoucher.fromJson)
          .toList(growable: false),
      usefulContacts: asJsonMapList(json['usefulContacts'])
          .map(CustomerUsefulContact.fromJson)
          .toList(growable: false),
    );
  }

  final String id;
  final String code;
  final String travelPackageId;
  final String packageTitle;
  final String? packageDescription;
  final String destination;
  final String country;
  final DateTime travelStartDate;
  final DateTime travelEndDate;
  final String status;
  final String paymentStatus;
  final double totalAmount;
  final double discountAmount;
  final String currency;
  final int travelersCount;
  final String? notes;
  final String? cancellationReason;
  final DateTime reservationDate;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;
  final String? coverImageUrl;
  final List<CustomerTraveler> travelers;
  final List<CustomerReservationItem> items;
  final List<CustomerVoucher> vouchers;
  final List<CustomerUsefulContact> usefulContacts;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'code': code,
      'travelPackageId': travelPackageId,
      'packageTitle': packageTitle,
      'packageDescription': packageDescription,
      'destination': destination,
      'country': country,
      'travelStartDate': travelStartDate.toIso8601String(),
      'travelEndDate': travelEndDate.toIso8601String(),
      'status': status,
      'paymentStatus': paymentStatus,
      'totalAmount': totalAmount,
      'discountAmount': discountAmount,
      'currency': currency,
      'travelersCount': travelersCount,
      'notes': notes,
      'cancellationReason': cancellationReason,
      'reservationDate': reservationDate.toIso8601String(),
      'confirmedAt': confirmedAt?.toIso8601String(),
      'cancelledAt': cancelledAt?.toIso8601String(),
      'coverImageUrl': coverImageUrl,
      'travelers': travelers
          .map((item) => item.toJson())
          .toList(growable: false),
      'items': items.map((item) => item.toJson()).toList(growable: false),
      'vouchers': vouchers.map((item) => item.toJson()).toList(growable: false),
      'usefulContacts': usefulContacts.map((item) => item.toJson()).toList(growable: false),
    };
  }
}

class CustomerTraveler {
  const CustomerTraveler({
    required this.id,
    required this.fullName,
    required this.type,
    required this.isPrimary,
    this.document,
    this.documentType,
  });

  factory CustomerTraveler.fromJson(Map<String, dynamic> json) {
    return CustomerTraveler(
      id: asRequiredString(json['id']),
      fullName: asRequiredString(json['fullName']),
      type: asRequiredString(json['type']),
      isPrimary: asBool(json['isPrimary']),
      document: asString(json['document']),
      documentType: asString(json['documentType']),
    );
  }

  final String id;
  final String fullName;
  final String type;
  final bool isPrimary;
  final String? document;
  final String? documentType;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'type': type,
      'isPrimary': isPrimary,
      'document': document,
      'documentType': documentType,
    };
  }
}

class CustomerUsefulContact {
  const CustomerUsefulContact({
    required this.id,
    required this.name,
    required this.type,
    required this.sortOrder,
    this.role,
    this.phone,
    this.email,
    this.whatsApp,
    this.notes,
    this.isVisibleToClient = true,
  });

  factory CustomerUsefulContact.fromJson(Map<String, dynamic> json) {
    return CustomerUsefulContact(
      id: asRequiredString(json['id']),
      name: asRequiredString(json['name']),
      type: asRequiredString(json['type']),
      role: asString(json['role']),
      phone: asString(json['phone']),
      email: asString(json['email']),
      whatsApp: asString(json['whatsApp']),
      notes: asString(json['notes']),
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

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'role': role,
      'phone': phone,
      'email': email,
      'whatsApp': whatsApp,
      'notes': notes,
      'type': type,
      'sortOrder': sortOrder,
      'isVisibleToClient': isVisibleToClient,
    };
  }
}

class CustomerReservationItem {
  const CustomerReservationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.sortOrder,
    required this.unitPrice,
    required this.quantity,
    required this.totalAmount,
    this.description,
    this.startAt,
    this.endAt,
    this.location,
    this.supplierName,
    this.confirmationCode,
    this.notes,
    this.detailsJson,
    this.currency,
    this.isVisibleToClient = false,
    this.voucherStorageKey,
    this.voucherFileName,
  });

  factory CustomerReservationItem.fromJson(Map<String, dynamic> json) {
    return CustomerReservationItem(
      id: asRequiredString(json['id']),
      type: asRequiredString(json['type']),
      title: asRequiredString(json['title']),
      description: asString(json['description']),
      startAt: asDateOrNull(json['startAt']),
      endAt: asDateOrNull(json['endAt']),
      location: asString(json['location']),
      supplierName: asString(json['supplierName']),
      confirmationCode: asString(json['confirmationCode']),
      notes: asString(json['notes']),
      detailsJson: asString(json['detailsJson']),
      sortOrder: asInt(json['sortOrder']),
      currency: asString(json['currency']),
      unitPrice: asDouble(json['unitPrice']),
      quantity: asInt(json['quantity']),
      totalAmount: asDouble(json['totalAmount']),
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
  final String? supplierName;
  final String? confirmationCode;
  final String? notes;
  final String? detailsJson;
  final int sortOrder;
  final String? currency;
  final double unitPrice;
  final int quantity;
  final double totalAmount;
  final bool isVisibleToClient;
  final String? voucherStorageKey;
  final String? voucherFileName;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type,
      'title': title,
      'description': description,
      'startAt': startAt?.toIso8601String(),
      'endAt': endAt?.toIso8601String(),
      'location': location,
      'supplierName': supplierName,
      'confirmationCode': confirmationCode,
      'notes': notes,
      'detailsJson': detailsJson,
      'sortOrder': sortOrder,
      'currency': currency,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'totalAmount': totalAmount,
      'isVisibleToClient': isVisibleToClient,
      'voucherStorageKey': voucherStorageKey,
      'voucherFileName': voucherFileName,
    };
  }
}
