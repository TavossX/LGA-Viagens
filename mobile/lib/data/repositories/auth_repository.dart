import '../local/app_database.dart';
import '../local/cache_service.dart';
import '../local/offline_file_manager.dart';
import '../local/token_store.dart';
import '../models/authenticated_user.dart';
import '../remote/api_client.dart';

class AuthRepository {
  AuthRepository({
    required this._apiClient,
    required this._tokenStore,
    required this._cacheService,
    required this._database,
    required this._fileManager,
  });

  final ApiClient _apiClient;
  final TokenStore _tokenStore;
  final CacheService _cacheService;
  final AppDatabase _database;
  final OfflineFileManager _fileManager;

  Future<AuthenticatedUser?> restoreSession() async {
    final token = await _tokenStore.readAccessToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final user = await _apiClient.customerMe();
      await _cacheService.saveProfile(user);
      return user;
    } on ApiException catch (error) {
      if (error.isConnectionError) {
        return _cacheService.readProfile();
      }

      await _tokenStore.clear();
      return null;
    }
  }

  Future<AuthenticatedUser> login({
    required String email,
    required String password,
  }) async {
    await _apiClient.customerLogin(email: email, password: password);

    final user = await _apiClient.customerMe();
    await _cacheService.saveProfile(user);

    return user;
  }

  Future<AuthenticatedUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String cpf,
    required String password,
    required bool acceptedTerms,
  }) async {
    await _apiClient.customerRegister(
      fullName: fullName,
      email: email,
      phone: phone,
      cpf: cpf,
      password: password,
      acceptedTerms: acceptedTerms,
    );

    final user = await _apiClient.customerMe();
    await _cacheService.saveProfile(user);

    return user;
  }

  Future<void> deleteAccount() async {
    await _apiClient.deleteAccount();
    await _tokenStore.clear();
    await _cacheService.clearAll();
    await _database.clearAll();
    await _fileManager.clearAll();
  }

  Future<void> logout() async {
    await _tokenStore.clear();
    await _cacheService.clearAll();
    await _database.clearAll();
    await _fileManager.clearAll();
  }
}
