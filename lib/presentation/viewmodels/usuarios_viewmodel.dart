import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/errors/api_exception.dart';
import '../../domain/entities/usuario_entity.dart';
import '../../domain/entities/usuario_input_entity.dart';
import '../../domain/usecases/create_usuario_usecase.dart';
import '../../domain/usecases/delete_usuario_usecase.dart';
import '../../domain/usecases/list_usuarios_usecase.dart';
import '../../domain/usecases/update_usuario_usecase.dart';
import 'view_state.dart';

class UsuariosViewModel extends ChangeNotifier {
  UsuariosViewModel({
    required ListUsuariosUseCase listUsuariosUseCase,
    required CreateUsuarioUseCase createUsuarioUseCase,
    required UpdateUsuarioUseCase updateUsuarioUseCase,
    required DeleteUsuarioUseCase deleteUsuarioUseCase,
  })  : _listUsuariosUseCase = listUsuariosUseCase,
        _createUsuarioUseCase = createUsuarioUseCase,
        _updateUsuarioUseCase = updateUsuarioUseCase,
        _deleteUsuarioUseCase = deleteUsuarioUseCase;

  final ListUsuariosUseCase _listUsuariosUseCase;
  final CreateUsuarioUseCase _createUsuarioUseCase;
  final UpdateUsuarioUseCase _updateUsuarioUseCase;
  final DeleteUsuarioUseCase _deleteUsuarioUseCase;

  static const Duration _requestTimeout = Duration(seconds: 20);

  ViewStatus _status = ViewStatus.idle;
  String? _errorMessage;
  final List<UsuarioEntity> _usuarios = [];

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<UsuarioEntity> get usuarios => List.unmodifiable(_usuarios);

  Future<void> loadUsuarios() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _listUsuariosUseCase().timeout(_requestTimeout);
      _usuarios
        ..clear()
        ..addAll(data);
      _status = ViewStatus.success;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al cargar usuarios.';
      _status = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<bool> createUsuario({
    required String email,
    required String nombre,
    required String telefono,
    required String password,
    String? role,
  }) async {
    if (email.trim().isEmpty || nombre.trim().isEmpty) {
      _errorMessage = 'Email y nombre son obligatorios.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    if (password.trim().isEmpty) {
      _errorMessage = 'La contrasena es obligatoria.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _createUsuarioUseCase(
        UsuarioInputEntity(
          email: email.trim(),
          nombre: nombre.trim(),
          telefono: telefono.trim(),
          password: password.trim(),
          role: role?.trim(),
        ),
      ).timeout(_requestTimeout);

      _usuarios.insert(0, created);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al crear usuario.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateUsuario({
    required String id,
    String? email,
    String? nombre,
    String? telefono,
    String? password,
    String? role,
  }) async {
    if (id.trim().isEmpty) {
      _errorMessage = 'ID de usuario invalido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _updateUsuarioUseCase(
        id,
        UsuarioInputEntity(
          email: email,
          nombre: nombre,
          telefono: telefono,
          password: password,
          role: role,
        ),
      ).timeout(_requestTimeout);

      final index = _usuarios.indexWhere((user) => user.id == id);
      if (index >= 0) {
        _usuarios[index] = updated;
      }

      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al actualizar usuario.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteUsuario(String id) async {
    if (id.trim().isEmpty) {
      _errorMessage = 'ID de usuario invalido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _deleteUsuarioUseCase(id).timeout(_requestTimeout);
      _usuarios.removeWhere((user) => user.id == id);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al eliminar usuario.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  String _mapError(Object error) {
    if (error is ApiException) {
      final details = _formatDetails(error.details);
      return details.isNotEmpty ? '${error.message} $details' : error.message;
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
