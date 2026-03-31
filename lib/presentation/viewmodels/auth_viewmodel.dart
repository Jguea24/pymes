import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../core/errors/api_exception.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/entities/usuario_input_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/update_usuario_me_usecase.dart';
import 'view_state.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required UpdateUsuarioMeUseCase updateUsuarioMeUseCase,
    required AuthRepository authRepository,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _updateUsuarioMeUseCase = updateUsuarioMeUseCase,
        _authRepository = authRepository;

  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final UpdateUsuarioMeUseCase _updateUsuarioMeUseCase;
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
      _currentUser =
          _isAuthenticated ? await _authRepository.getStoredUser() : null;
    } catch (_) {
      _isAuthenticated = false;
      _currentUser = null;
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
      _errorMessage = _mapErrorMessage(e);
      _setStatus(ViewStatus.error);
    }
  }

  Future<void> register({
    required String empresaNombre,
    required String plan,
    required String email,
    required String nombre,
    required String telefono,
    required String password,
    required String confirmPassword,
  }) async {
    _setStatus(ViewStatus.loading);
    _errorMessage = null;

    try {
      await _registerUseCase(
        empresaNombre: empresaNombre,
        plan: plan,
        email: email,
        nombre: nombre,
        telefono: telefono,
        password: password,
        confirmPassword: confirmPassword,
      );
      _setStatus(ViewStatus.success);
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _setStatus(ViewStatus.error);
    }
  }

  Future<bool> updateProfile(AuthUserEntity user, {Uint8List? photoBytes, String? photoName, String? photoPath}) async {
    _setStatus(ViewStatus.loading);
    _errorMessage = null;

    try {
      final fullName = user.fullName.trim();
      final nombre = fullName.isNotEmpty ? fullName : user.displayName;
      final input = UsuarioInputEntity(
        nombre: nombre.trim().isEmpty ? null : nombre,
        telefono: user.phone,
        fotoBytes: photoBytes,
        fotoName: photoName,
        fotoPath: photoPath,
      );

      final updated = await _updateUsuarioMeUseCase(input);
      final mergedName = (updated.nombre ?? nombre).trim();

      final nextUser = user.copyWith(
        firstName: mergedName.isNotEmpty ? mergedName : user.firstName,
        lastName: mergedName.isNotEmpty ? null : user.lastName,
        phone: updated.telefono ?? user.phone,
        role: updated.role ?? user.role,
        isStaff: updated.isStaff ?? user.isStaff,
        birthDate: user.birthDate,
        phoneCountryCode: user.phoneCountryCode,
        photoUrl: updated.foto ?? user.photoUrl,
        empresaNombre: user.empresaNombre,
        address: user.address,
      );

      await _authRepository.updateStoredUser(nextUser);
      _currentUser = nextUser;
      _setStatus(ViewStatus.success);
      return true;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _setStatus(ViewStatus.error);
      return false;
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

  String _mapErrorMessage(Object error) {
    if (error is ApiException) {
      final details = _formatDetails(error.details);
      if (details.isEmpty) {
        return error.message;
      }
      return '${error.message} $details';
    }
    return error.toString();
  }

  String _formatDetails(dynamic details) {
    if (details == null) {
      return '';
    }
    if (details is String) {
      return details.trim();
    }
    if (details is List) {
      return details
          .map((item) => _formatDetails(item))
          .where((item) => item.isNotEmpty)
          .join(' | ');
    }
    if (details is Map) {
      final values = <String>[];
      for (final entry in details.entries) {
        final text = _formatDetails(entry.value);
        if (text.isNotEmpty) {
          values.add('${entry.key}: $text');
        }
      }
      return values.join(' | ');
    }
    return details.toString();
  }
}












