import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/authenticated_user.dart';
import '../models/customer_reservation.dart';
import '../models/customer_voucher.dart';
import '../models/json_helpers.dart';

class CacheService {
  CacheService(this._preferences);

  final SharedPreferences _preferences;

  static const String _prefix = 'lga.cache.';
  static const String _profileKey = '${_prefix}profile';
  static const String _reservationsKey = '${_prefix}reservations';

  static String _reservationKey(String id) => '${_prefix}reservation.$id';
  static String _voucherKey(String id) => '${_prefix}voucher.$id';

  Future<void> saveProfile(AuthenticatedUser user) {
    return _preferences.setString(_profileKey, jsonEncode(user.toJson()));
  }

  AuthenticatedUser? readProfile() {
    final raw = _preferences.getString(_profileKey);

    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      return AuthenticatedUser.fromJson(asJsonMap(jsonDecode(raw)));
    } on FormatException {
      return null;
    }
  }

  Future<void> saveReservations(List<CustomerReservation> reservations) {
    final payload = reservations
        .map((reservation) => reservation.toJson())
        .toList(growable: false);

    return _preferences.setString(_reservationsKey, jsonEncode(payload));
  }

  List<CustomerReservation>? readReservations() {
    final raw = _preferences.getString(_reservationsKey);

    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! List) {
        return null;
      }

      return decoded
          .map((item) => CustomerReservation.fromJson(asJsonMap(item)))
          .toList(growable: false);
    } on FormatException {
      return null;
    }
  }

  Future<void> saveReservation(CustomerReservationDetails details) {
    return _preferences.setString(
      _reservationKey(details.id),
      jsonEncode(details.toJson()),
    );
  }

  CustomerReservationDetails? readReservation(String id) {
    final raw = _preferences.getString(_reservationKey(id));

    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      return CustomerReservationDetails.fromJson(asJsonMap(jsonDecode(raw)));
    } on FormatException {
      return null;
    }
  }

  Future<void> saveVoucher(CustomerVoucher voucher) {
    return _preferences.setString(
      _voucherKey(voucher.id),
      jsonEncode(voucher.toJson()),
    );
  }

  CustomerVoucher? readVoucher(String id) {
    final raw = _preferences.getString(_voucherKey(id));

    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      return CustomerVoucher.fromJson(asJsonMap(jsonDecode(raw)));
    } on FormatException {
      return null;
    }
  }

  Future<void> clearAll() async {
    final keys = _preferences
        .getKeys()
        .where((key) => key.startsWith(_prefix))
        .toList(growable: false);

    for (final key in keys) {
      await _preferences.remove(key);
    }
  }
}
