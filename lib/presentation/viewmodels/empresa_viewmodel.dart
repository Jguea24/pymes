import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/errors/api_exception.dart';
import '../../domain/entities/empresa_entity.dart';
import '../../domain/usecases/get_empresa_me_usecase.dart';
import 'view_state.dart';

class EmpresaViewModel extends ChangeNotifier {
  EmpresaViewModel({
    required GetEmpresaMeUseCase getEmpresaMeUseCase,
  }) : _getEmpresaMeUseCase = getEmpresaMeUseCase;

  final GetEmpresaMeUseCase _getEmpresaMeUseCase;

  static const Duration _requestTimeout = Duration(seconds: 20);

  ViewStatus _status = ViewStatus.idle;
  String? _errorMessage;
  EmpresaEntity? _empresa;

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  EmpresaEntity? get empresa => _empresa;

  Future<void> loadEmpresa({bool showLoader = true}) async {
    if (showLoader) {
      _status = ViewStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final data = await _getEmpresaMeUseCase().timeout(_requestTimeout);
      _empresa = data;
      _status = ViewStatus.success;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al cargar la empresa.';
      _status = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
    }

    notifyListeners();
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
