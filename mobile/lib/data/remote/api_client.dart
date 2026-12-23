import 'package:dio/dio.dart';

import '../local/token_store.dart';
import '../models/authenticated_user.dart';
import '../models/customer_reservation.dart';
import '../models/customer_voucher.dart';
import '../models/download_urls.dart';
import '../models/json_helpers.dart';
import '../models/package_full.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.isConnectionError = false,
  });

  final String message;
  final int? statusCode;
  final bool isConnectionError;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({required String baseUrl, required this._tokenStore}) {
    final normalizedBaseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');

    _dio = Dio(
      BaseOptions(
        baseUrl: normalizedBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 25),
        sendTimeout: const Duration(seconds: 15),
        headers: const <String, dynamic>{'Accept': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStore.readAccessToken();

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
      ),
    );
  }

  final TokenStore _tokenStore;
  late final Dio _dio;

  Future<void> customerLogin({
    required String email,
    required String password,
  }) {
    return _request(() async {
      final response = await _dio.post<Object?>(
        '/api/v1/auth/customer/login',
        data: <String, dynamic>{'email': email.trim(), 'password': password},
      );

      final data = asJsonMap(response.data);
      final accessToken = asString(data['accessToken']);

      if (accessToken == null || accessToken.isEmpty) {
        throw const ApiException('A API não retornou um token de acesso.');
      }

      await _tokenStore.writeAccessToken(accessToken);
    });
  }

  Future<void> customerRegister({
    required String fullName,
    required String email,
    required String phone,
    required String cpf,
    required String password,
    required bool acceptedTerms,
  }) {
    return _request(() async {
      final response = await _dio.post<Object?>(
        '/api/v1/auth/customer/register',
        data: <String, dynamic>{
          'fullName': fullName.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'cpf': cpf.trim(),
          'password': password,
          'acceptedTerms': acceptedTerms,
        },
      );

      final data = asJsonMap(response.data);
      final accessToken = asString(data['accessToken']);

      if (accessToken == null || accessToken.isEmpty) {
        throw const ApiException('A API não retornou um token de acesso.');
      }

      await _tokenStore.writeAccessToken(accessToken);
    });
  }

  Future<AuthenticatedUser> customerMe() {
    return _request(() async {
      final response = await _dio.get<Object?>('/api/v1/auth/customer/me');
      return AuthenticatedUser.fromJson(asJsonMap(response.data));
    });
  }

  Future<void> deleteAccount() {
    return _request(() async {
      await _dio.delete<Object?>('/api/v1/customer/account');
    });
  }

  Future<List<CustomerReservation>> getReservations() {
    return _request(() async {
      final response = await _dio.get<Object?>('/api/v1/customer/reservations');

      return asJsonMapList(response.data)
          .map(CustomerReservation.fromJson)
          .toList(growable: false);
    });
  }

  Future<CustomerReservationDetails> getReservation(String id) {
    return _request(() async {
      final response = await _dio.get<Object?>(
        '/api/v1/customer/reservations/$id',
      );

      return CustomerReservationDetails.fromJson(asJsonMap(response.data));
    });
  }

  Future<CustomerVoucher> getVoucher(String id) {
    return _request(() async {
      final response = await _dio.get<Object?>('/api/v1/customer/vouchers/$id');

      return CustomerVoucher.fromJson(asJsonMap(response.data));
    });
  }

  Future<Map<String, dynamic>> getPackageFullJson(String id) {
    return _request(() async {
      final response = await _dio.get<Object?>(
        '/api/v1/travel-packages/$id/full',
      );

      return asJsonMap(response.data);
    });
  }

  Future<PackageSyncStatus> getPackageSyncStatus(String id, {String? etag}) {
    return _request(() async {
      final response = await _dio.get<Object?>(
        '/api/v1/travel-packages/$id/sync-status',
        queryParameters: etag == null ? null : <String, dynamic>{'etag': etag},
      );

      return PackageSyncStatus.fromJson(asJsonMap(response.data));
    });
  }

  Future<DownloadUrls> getDownloadUrls(String id) {
    return _request(() async {
      final response = await _dio.get<Object?>(
        '/api/v1/travel-packages/$id/download-urls',
      );

      return DownloadUrls.fromJson(asJsonMap(response.data));
    });
  }

  Future<T> _request<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw _mapDioError(error);
    } on FormatException {
      throw const ApiException('Resposta inválida da API.');
    }
  }

  ApiException _mapDioError(DioException error) {
    final response = error.response;

    if (response != null) {
      final data = response.data;

      if (data is Map) {
        final payload = asJsonMap(data);
        final errors = payload['errors'];

        if (errors is Map) {
          for (final value in errors.values) {
            if (value is List) {
              for (final item in value) {
                final message = asString(item);

                if (message != null && message.isNotEmpty) {
                  return ApiException(message, statusCode: response.statusCode);
                }
              }
            } else {
              final message = asString(value);

              if (message != null && message.isNotEmpty) {
                return ApiException(message, statusCode: response.statusCode);
              }
            }
          }
        }

        final detail = asString(payload['detail']);
        final title = asString(payload['title']);

        return ApiException(
          detail ?? title ?? 'A API retornou um erro inesperado.',
          statusCode: response.statusCode,
        );
      }

      return ApiException(
        'A API retornou o status ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }

    final isConnectionError = switch (error.type) {
      DioExceptionType.connectionError => true,
      DioExceptionType.connectionTimeout => true,
      DioExceptionType.receiveTimeout => true,
      DioExceptionType.sendTimeout => true,
      _ => false,
    };

    if (isConnectionError) {
      return const ApiException(
        'Sem conexão com o servidor. Verifique sua internet.',
        isConnectionError: true,
      );
    }

    return const ApiException('Não foi possível concluir a solicitação.');
  }
}
