import 'package:flutter/foundation.dart';

import '../../domain/entities/tracking_entity.dart';
import '../../domain/entities/tracking_input_entity.dart';
import '../../domain/repositories/tracking_repository.dart';
import 'view_state.dart';

class TrackingViewModel extends ChangeNotifier {
  TrackingViewModel({required TrackingRepository trackingRepository})
    : _trackingRepository = trackingRepository;

  final TrackingRepository _trackingRepository;

  final List<TrackingEntity> _trackingEvents = [];
  ViewStatus _status = ViewStatus.idle;
  String? _errorMessage;

  List<TrackingEntity> get trackingEvents => List.unmodifiable(_trackingEvents);
  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> loadTracking({int? routeId}) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _trackingRepository.listTracking(routeId: routeId);
      _trackingEvents
        ..clear()
        ..addAll(data);
      _status = ViewStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _status = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<void> createTracking(TrackingInputEntity input) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _trackingRepository.createTracking(input);
      _trackingEvents.insert(0, created);
      _status = ViewStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _status = ViewStatus.error;
    }

    notifyListeners();
  }
}

