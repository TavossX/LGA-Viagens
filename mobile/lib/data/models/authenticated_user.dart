import 'json_helpers.dart';

class AuthenticatedUser {
  const AuthenticatedUser({
    this.id,
    this.name,
    this.email,
    this.role,
    this.tokenType,
    this.customerId,
  });

  factory AuthenticatedUser.fromJson(Map<String, dynamic> json) {
    return AuthenticatedUser(
      id: asString(json['id']),
      name: asString(json['name']),
      email: asString(json['email']),
      role: asString(json['role']),
      tokenType: asString(json['tokenType']),
      customerId: asString(json['customerId']),
    );
  }

  final String? id;
  final String? name;
  final String? email;
  final String? role;
  final String? tokenType;
  final String? customerId;

  String get displayName {
    final value = name?.trim();
    if (value == null || value.isEmpty) {
      return 'Viajante';
    }

    return value;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'tokenType': tokenType,
      'customerId': customerId,
    };
  }
}
