import 'package:flutter/foundation.dart';

import '../../data/models/authenticated_user.dart';
import '../../data/remote/api_client.dart';
import '../../data/repositories/auth_repository.dart';

enum AuthStatus { loading, unauthenticated, authenticated }

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.loading;
  AuthenticatedUser? _user;
  bool _isBusy = false;
  String? _error;

  AuthStatus get status => _status;
  AuthenticatedUser? get user => _user;
  bool get isBusy => _isBusy;
  String? get error => _error;

  Future<void> restore() async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final restoredUser = await _repository.restoreSession();

      _user = restoredUser;
      _status = restoredUser == null
          ? AuthStatus.unauthenticated
          : AuthStatus.authenticated;
    } catch (_) {
      _user = null;
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _repository.login(email: email, password: password);
      _status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (error) {
      _error = error.message;
      return false;
    } catch (_) {
      _error = 'Não foi possível entrar. Tente novamente.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String cpf,
    required String password,
    required bool acceptedTerms,
  }) async {
    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _repository.register(
        fullName: fullName,
        email: email,
        phone: phone,
        cpf: cpf,
        password: password,
        acceptedTerms: acceptedTerms,
      );
      _status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (error) {
      _error = error.message;
      return false;
    } catch (_) {
      _error = 'Não foi possível criar sua conta. Tente novamente.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_error == null) {
      return;
    }

    _error = null;
    notifyListeners();
  }

  Future<bool> deleteAccount() async {
    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteAccount();

      _user = null;
      _status = AuthStatus.unauthenticated;
      return true;
    } on ApiException catch (error) {
      _error = error.message;
      return false;
    } catch (_) {
      _error = 'Não foi possível excluir sua conta. Tente novamente.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();

    _user = null;
    _error = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
