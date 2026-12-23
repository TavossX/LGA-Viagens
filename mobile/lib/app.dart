import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/theme/lga_colors.dart';
import 'core/theme/lga_theme.dart';
import 'core/widgets/lga_logo.dart';
import 'data/local/offline_file_manager.dart';
import 'data/repositories/package_repository.dart';
import 'data/repositories/reservation_repository.dart';
import 'data/repositories/sync_service.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/trips/trips_screen.dart';

class LgaApp extends StatelessWidget {
  const LgaApp({
    super.key,
    required this.authController,
    required this.reservationRepository,
    required this.packageRepository,
    required this.syncService,
    required this.fileManager,
  });

  final AuthController authController;
  final ReservationRepository reservationRepository;
  final PackageRepository packageRepository;
  final SyncService syncService;
  final OfflineFileManager fileManager;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LGA Viagens',
      debugShowCheckedModeBanner: false,
      theme: LgaTheme.light(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const <Locale>[Locale('pt', 'BR')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: ListenableBuilder(
        listenable: authController,
        builder: (context, _) {
          return switch (authController.status) {
            AuthStatus.loading => const _SplashScreen(),
            AuthStatus.unauthenticated => LoginScreen(auth: authController),
            AuthStatus.authenticated => TripsScreen(
              auth: authController,
              repository: reservationRepository,
              packageRepository: packageRepository,
              syncService: syncService,
              fileManager: fileManager,
            ),
          };
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[LgaColors.brand950, LgaColors.brand800],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LgaLogo(onDark: true, height: 52),
                SizedBox(height: 28),
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
