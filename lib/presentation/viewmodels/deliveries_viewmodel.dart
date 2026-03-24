import 'package:flutter/foundation.dart';

import '../../domain/entities/delivery_point_entity.dart';
import '../../domain/entities/delivery_proof_input_entity.dart';
import '../../domain/repositories/deliveries_repository.dart';
import 'view_state.dart';

class DeliveriesViewModel extends ChangeNotifier {
  DeliveriesViewModel({required DeliveriesRepository deliveriesRepository})
    : _deliveriesRepository = deliveriesRepository;

  final DeliveriesRepository _deliveriesRepository;

  final List<DeliveryPointEntity> _deliveryPoints = [];
  ViewStatus _fetchStatus = ViewStatus.idle;
  ViewStatus _actionStatus = ViewStatus.idle;
  String? _errorMessage;
  int? _routeId;

  List<DeliveryPointEntity> get deliveryPoints => List.unmodifiable(_deliveryPoints);
  ViewStatus get fetchStatus => _fetchStatus;
  ViewStatus get actionStatus => _actionStatus;
  String? get errorMessage => _errorMessage;

  Future<void> loadForRoute(int routeId) async {
    _routeId = routeId;
    _fetchStatus = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _deliveriesRepository.getDeliveryPoints(routeId: routeId);
      _deliveryPoints
        ..clear()
        ..addAll(data);
      _fetchStatus = ViewStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _fetchStatus = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<void> updateStatus({
    required int deliveryPointId,
    required String status,
  }) async {
    _actionStatus = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _deliveriesRepository.updateDeliveryStatus(
        deliveryPointId: deliveryPointId,
        status: status,
      );
      if (_routeId != null) {
        await loadForRoute(_routeId!);
      }
      _actionStatus = ViewStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _actionStatus = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<void> uploadProof(DeliveryProofInputEntity input) async {
    _actionStatus = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _deliveriesRepository.uploadDeliveryProof(input);
      if (_routeId != null) {
        await loadForRoute(_routeId!);
      }
      _actionStatus = ViewStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _actionStatus = ViewStatus.error;
    }

    notifyListeners();
  }

  void clearActionState() {
    _actionStatus = ViewStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }
}

