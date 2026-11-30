import '../local/cache_service.dart';
import '../models/customer_reservation.dart';
import '../models/customer_voucher.dart';
import '../remote/api_client.dart';
import 'repository_result.dart';

class ReservationRepository {
  ReservationRepository({
    required this._apiClient,
    required this._cacheService,
  });

  final ApiClient _apiClient;
  final CacheService _cacheService;

  Future<RepositoryResult<List<CustomerReservation>>>
  fetchReservations() async {
    try {
      final reservations = await _apiClient.getReservations();
      await _cacheService.saveReservations(reservations);

      return RepositoryResult<List<CustomerReservation>>(data: reservations);
    } on ApiException catch (error) {
      if (error.isConnectionError) {
        final cached = _cacheService.readReservations();

        if (cached != null) {
          return RepositoryResult<List<CustomerReservation>>(
            data: cached,
            fromCache: true,
          );
        }
      }

      rethrow;
    }
  }

  Future<RepositoryResult<CustomerReservationDetails>> fetchReservation(
    String id,
  ) async {
    try {
      final details = await _apiClient.getReservation(id);
      await _cacheService.saveReservation(details);

      for (final voucher in details.vouchers) {
        await _cacheService.saveVoucher(voucher);
      }

      return RepositoryResult<CustomerReservationDetails>(data: details);
    } on ApiException catch (error) {
      if (error.isConnectionError) {
        final cached = _cacheService.readReservation(id);

        if (cached != null) {
          return RepositoryResult<CustomerReservationDetails>(
            data: cached,
            fromCache: true,
          );
        }
      }

      rethrow;
    }
  }

  Future<RepositoryResult<CustomerVoucher>> fetchVoucher(String id) async {
    try {
      final voucher = await _apiClient.getVoucher(id);
      await _cacheService.saveVoucher(voucher);

      return RepositoryResult<CustomerVoucher>(data: voucher);
    } on ApiException catch (error) {
      if (error.isConnectionError) {
        final cached = _cacheService.readVoucher(id);

        if (cached != null) {
          return RepositoryResult<CustomerVoucher>(
            data: cached,
            fromCache: true,
          );
        }
      }

      rethrow;
    }
  }
}
