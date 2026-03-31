import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/errors/api_exception.dart';
import '../../domain/entities/delivery_point_entity.dart';
import '../../domain/entities/delivery_proof_input_entity.dart';
import '../../domain/repositories/deliveries_repository.dart';
import 'view_state.dart';

class DeliveriesViewModel extends ChangeNotifier {
  DeliveriesViewModel({required DeliveriesRepository deliveriesRepository})
      : _deliveriesRepository = deliveriesRepository;

  final DeliveriesRepository _deliveriesRepository;

  static const Duration _requestTimeout = Duration(seconds: 20);

  final List<DeliveryPointEntity> _deliveryPoints = [];
  ViewStatus _fetchStatus = ViewStatus.idle;
  ViewStatus _actionStatus = ViewStatus.idle;
  String? _errorMessage;
  String? _routeId;

  List<DeliveryPointEntity> get deliveryPoints => List.unmodifiable(_deliveryPoints);
  ViewStatus get fetchStatus => _fetchStatus;
  ViewStatus get actionStatus => _actionStatus;
  String? get errorMessage => _errorMessage;

  Future<void> loadForRoute(String routeId, {bool showLoader = true}) async {
    _routeId = routeId;
    if (showLoader) {
      _fetchStatus = ViewStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final data = await _deliveriesRepository
          .getDeliveryPoints(routeId: routeId)
          .timeout(_requestTimeout);
      _deliveryPoints
        ..clear()
        ..addAll(data);
      _fetchStatus = ViewStatus.success;
    } on TimeoutException {
      _errorMessage = 'No se pudo cargar paradas a tiempo. Intenta de nuevo.';
      _fetchStatus = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _fetchStatus = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<void> updateStatus({
    required String deliveryPointId,
    required String status,
  }) async {
    _actionStatus = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _deliveriesRepository
          .updateDeliveryStatus(
            deliveryPointId: deliveryPointId,
            status: status,
          )
          .timeout(_requestTimeout);

      if (_routeId != null) {
        await loadForRoute(_routeId!, showLoader: false);
      }
      _actionStatus = ViewStatus.success;
    } on TimeoutException {
      _errorMessage = 'La actualizacion tardo demasiado. Vuelve a intentar.';
      _actionStatus = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _actionStatus = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<void> uploadProof(DeliveryProofInputEntity input) async {
    _actionStatus = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _deliveriesRepository
          .uploadDeliveryProof(input)
          .timeout(_requestTimeout);
      if (_routeId != null) {
        await loadForRoute(_routeId!, showLoader: false);
      }
      _actionStatus = ViewStatus.success;
    } on TimeoutException {
      _errorMessage = 'La subida de evidencia tardo demasiado. Reintenta.';
      _actionStatus = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _actionStatus = ViewStatus.error;
    }

    notifyListeners();
  }

  void clearActionState() {
    _actionStatus = ViewStatus.idle;
    _errorMessage = null;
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
