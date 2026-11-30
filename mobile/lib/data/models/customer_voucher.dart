import 'json_helpers.dart';

class CustomerVoucher {
  const CustomerVoucher({
    required this.id,
    required this.code,
    required this.type,
    required this.status,
    required this.qrPayload,
    required this.validFrom,
    required this.validUntil,
    required this.issuedAt,
    this.reservationId,
    this.reservationItemId,
    this.reservationCode,
    this.usedAt,
    this.supplierName,
    this.location,
    this.itemTitle,
    this.snapshotJson,
    this.instructions,
  });

  factory CustomerVoucher.fromJson(Map<String, dynamic> json) {
    return CustomerVoucher(
      id: asRequiredString(json['id']),
      reservationId: asString(json['reservationId']),
      reservationItemId: asString(json['reservationItemId']),
      reservationCode: asString(json['reservationCode']),
      code: asRequiredString(json['code']),
      type: asRequiredString(json['type']),
      status: asRequiredString(json['status']),
      qrPayload: asRequiredString(json['qrPayload']),
      validFrom: asDate(json['validFrom']),
      validUntil: asDate(json['validUntil']),
      issuedAt: asDate(json['issuedAt']),
      usedAt: asDateOrNull(json['usedAt']),
      supplierName: asString(json['supplierName']),
      location: asString(json['location']),
      itemTitle: asString(json['itemTitle']),
      snapshotJson: asString(json['snapshotJson']),
      instructions: asString(json['instructions']),
    );
  }

  final String id;
  final String? reservationId;
  final String? reservationItemId;
  final String? reservationCode;
  final String code;
  final String type;
  final String status;
  final String qrPayload;
  final DateTime validFrom;
  final DateTime validUntil;
  final DateTime issuedAt;
  final DateTime? usedAt;
  final String? supplierName;
  final String? location;
  final String? itemTitle;
  final String? snapshotJson;
  final String? instructions;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'reservationId': reservationId,
      'reservationItemId': reservationItemId,
      'reservationCode': reservationCode,
      'code': code,
      'type': type,
      'status': status,
      'qrPayload': qrPayload,
      'validFrom': validFrom.toIso8601String(),
      'validUntil': validUntil.toIso8601String(),
      'issuedAt': issuedAt.toIso8601String(),
      'usedAt': usedAt?.toIso8601String(),
      'supplierName': supplierName,
      'location': location,
      'itemTitle': itemTitle,
      'snapshotJson': snapshotJson,
      'instructions': instructions,
    };
  }
}
