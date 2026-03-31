import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/errors/api_exception.dart';
import '../../domain/entities/cash_payment_input_entity.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/entities/transfer_payment_input_entity.dart';
import '../../domain/usecases/confirm_payment_usecase.dart';
import '../../domain/usecases/create_cash_payment_usecase.dart';
import '../../domain/usecases/create_transfer_payment_usecase.dart';
import '../../domain/usecases/get_payment_usecase.dart';
import 'view_state.dart';

class PaymentsViewModel extends ChangeNotifier {
  PaymentsViewModel({
    required CreateTransferPaymentUseCase createTransferPaymentUseCase,
    required CreateCashPaymentUseCase createCashPaymentUseCase,
    required GetPaymentUseCase getPaymentUseCase,
    required ConfirmPaymentUseCase confirmPaymentUseCase,
  })  : _createTransferPaymentUseCase = createTransferPaymentUseCase,
        _createCashPaymentUseCase = createCashPaymentUseCase,
        _getPaymentUseCase = getPaymentUseCase,
        _confirmPaymentUseCase = confirmPaymentUseCase;

  final CreateTransferPaymentUseCase _createTransferPaymentUseCase;
  final CreateCashPaymentUseCase _createCashPaymentUseCase;
  final GetPaymentUseCase _getPaymentUseCase;
  final ConfirmPaymentUseCase _confirmPaymentUseCase;

  static const Duration _requestTimeout = Duration(seconds: 25);

  ViewStatus _status = ViewStatus.idle;
  String? _errorMessage;
  PaymentEntity? _currentPayment;

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  PaymentEntity? get currentPayment => _currentPayment;

  Future<bool> createTransfer(TransferPaymentInputEntity input) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final payment = await _createTransferPaymentUseCase(input)
          .timeout(_requestTimeout);
      _currentPayment = payment;
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al enviar la transferencia.';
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

  Future<bool> createCash(CashPaymentInputEntity input) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final payment = await _createCashPaymentUseCase(input)
          .timeout(_requestTimeout);
      _currentPayment = payment;
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al registrar pago en efectivo.';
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

  Future<void> getPayment(String id) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentPayment = await _getPaymentUseCase(id)
          .timeout(_requestTimeout);
      _status = ViewStatus.success;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al cargar el pago.';
      _status = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<bool> confirmPayment(String id) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentPayment = await _confirmPaymentUseCase(id)
          .timeout(_requestTimeout);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al confirmar el pago.';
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

  void clearStatus() {
    _status = ViewStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }

  String _mapError(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 403) {
        return 'No tienes permisos para registrar pagos con este usuario.';
      }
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
