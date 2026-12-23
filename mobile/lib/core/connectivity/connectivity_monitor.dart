import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Indica se há alguma interface de rede ativa.
bool hasConnection(List<ConnectivityResult> results) {
  return results.any((result) => result != ConnectivityResult.none);
}

/// Acompanha mudanças de conectividade para exibir status online/offline.
///
/// Observação: reporta presença de rede, não se a internet está alcançável.
class ConnectivityMonitor extends ChangeNotifier {
  ConnectivityMonitor({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity() {
    unawaited(_init());
  }

  final Connectivity _connectivity;
  bool _isOnline = true;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool get isOnline => _isOnline;

  Future<void> _init() async {
    _set(await _connectivity.checkConnectivity());
    _subscription = _connectivity.onConnectivityChanged.listen(_set);
  }

  void _set(List<ConnectivityResult> results) {
    final online = hasConnection(results);

    if (online != _isOnline) {
      _isOnline = online;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
