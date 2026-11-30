import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'data/local/cache_service.dart';
import 'data/local/token_store.dart';
import 'data/remote/api_client.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/reservation_repository.dart';
import 'features/auth/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');

  final preferences = await SharedPreferences.getInstance();
  final tokenStore = TokenStore();
  final cacheService = CacheService(preferences);
  final apiClient = ApiClient(
    baseUrl: AppConfig.apiBaseUrl,
    tokenStore: tokenStore,
  );
  final authRepository = AuthRepository(
    apiClient: apiClient,
    tokenStore: tokenStore,
    cacheService: cacheService,
  );
  final reservationRepository = ReservationRepository(
    apiClient: apiClient,
    cacheService: cacheService,
  );
  final authController = AuthController(authRepository);

  runApp(
    LgaApp(
      authController: authController,
      reservationRepository: reservationRepository,
    ),
  );

  unawaited(authController.restore());
}
