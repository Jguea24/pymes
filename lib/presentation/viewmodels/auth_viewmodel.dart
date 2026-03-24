import 'package:flutter/foundation.dart';

import '../../domain/entities/auth_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'view_state.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required AuthRepository authRepository,
  }) : _loginUseCase = loginUseCase,
       _registerUseCase = registerUseCase,
       _authRepository = authRepository;

  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final AuthRepository _authRepository;

  ViewStatus _status = ViewStatus.idle;
  String? _errorMessage;
  bool _isAuthenticated = false;
  bool _isCheckingSession = false;
  AuthUserEntity? _currentUser;

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  bool get isCheckingSession => _isCheckingSession;
  AuthUserEntity? get currentUser => _currentUser;

  Future<void> restoreSession() async {
    _isCheckingSession = true;
    notifyListeners();

    try {
      _isAuthenticated = await _authRepository.hasSession();
      _currentUser = _isAuthenticated ? await _authRepository.getStoredUser() : null;
    } finally {
      _isCheckingSession = false;
      notifyListeners();
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _setStatus(ViewStatus.loading);
    _errorMessage = null;

    try {
      _currentUser = await _loginUseCase(email: email, password: password);
      _isAuthenticated = true;
      _setStatus(ViewStatus.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(ViewStatus.error);
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String confirmPassword,
    required String firstName,
    required String lastName,
    required String address,
    required String birthDate,
  }) async {
    _setStatus(ViewStatus.loading);
    _errorMessage = null;

    try {
      await _registerUseCase(
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        firstName: firstName,
        lastName: lastName,
        address: address,
        birthDate: birthDate,
      );
      _setStatus(ViewStatus.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(ViewStatus.error);
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _isAuthenticated = false;
    _currentUser = null;
    _status = ViewStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }

  void clearStatus() {
    _status = ViewStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }

  void _setStatus(ViewStatus status) {
    _status = status;
    notifyListeners();
  }
}
