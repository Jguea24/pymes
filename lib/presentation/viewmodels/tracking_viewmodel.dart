import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/config/env.dart';
import '../../core/errors/api_exception.dart';
import '../../core/network/tracking_socket_service.dart';
import '../../core/location/location_service.dart';
import '../../core/storage/token_storage.dart';
import '../../core/storage/tracking_queue_storage.dart';
import '../../domain/entities/tracking_entity.dart';
import '../../domain/entities/tracking_input_entity.dart';
import '../../domain/repositories/tracking_repository.dart';
import 'view_state.dart';

class TrackingViewModel extends ChangeNotifier {
  TrackingViewModel({
    required TrackingRepository trackingRepository,
    required TrackingQueueStorage queueStorage,
    required LocationService locationService,
    required TrackingSocketService socketService,
    required TokenStorage tokenStorage,
  })  : _trackingRepository = trackingRepository,
        _queueStorage = queueStorage,
        _locationService = locationService,
        _socketService = socketService,
        _tokenStorage = tokenStorage;

  final TrackingRepository _trackingRepository;
  final TrackingQueueStorage _queueStorage;
  final LocationService _locationService;
  final TrackingSocketService _socketService;
  final TokenStorage _tokenStorage;

  static const Duration _requestTimeout = Duration(seconds: 20);
  static const Duration _defaultAutoSyncInterval = Duration(seconds: 25);
  static const Duration _defaultLiveTrackingInterval = Duration(seconds: 30);
  static const Duration _defaultRealtimeMapInterval = Duration(seconds: 8);

  final List<TrackingEntity> _trackingEvents = [];
  ViewStatus _status = ViewStatus.idle;
  ViewStatus _syncStatus = ViewStatus.idle;
  String? _errorMessage;
  String? _syncErrorMessage;
  int _pendingCount = 0;
  String? _activeDriverId;

  Timer? _autoSyncTimer;
  Duration _autoSyncInterval = _defaultAutoSyncInterval;
  DateTime? _lastSyncAttemptAt;

  Timer? _realtimeMapTimer;
  Duration _realtimeMapInterval = _defaultRealtimeMapInterval;
  DateTime? _lastMapRefreshAt;

  Timer? _liveTrackingTimer;
  Duration _liveTrackingInterval = _defaultLiveTrackingInterval;
  DateTime? _lastLiveTrackingAt;
  bool _liveTrackingTickInProgress = false;

  StreamSubscription? _socketSubscription;
  bool _socketConnected = false;

  List<TrackingEntity> get trackingEvents => List.unmodifiable(_trackingEvents);
  ViewStatus get status => _status;
  ViewStatus get syncStatus => _syncStatus;
  String? get errorMessage => _errorMessage;
  String? get syncErrorMessage => _syncErrorMessage;
  int get pendingCount => _pendingCount;

  bool get autoSyncEnabled => _autoSyncTimer != null;
  int get autoSyncEverySeconds => _autoSyncInterval.inSeconds;
  DateTime? get lastSyncAttemptAt => _lastSyncAttemptAt;

  bool get realtimeMapEnabled => _realtimeMapTimer != null;
  int get realtimeMapEverySeconds => _realtimeMapInterval.inSeconds;
  DateTime? get lastMapRefreshAt => _lastMapRefreshAt;

  bool get liveTrackingEnabled => _liveTrackingTimer != null;
  int get liveTrackingEverySeconds => _liveTrackingInterval.inSeconds;
  DateTime? get lastLiveTrackingAt => _lastLiveTrackingAt;

  bool get socketConnected => _socketConnected;
  String? get activeDriverId => _activeDriverId;

  Future<void> prepareForDriver(String driverId) async {
    _activeDriverId = driverId;
    await _loadPendingCount();
    await loadTracking(driverId: driverId);
  }

  void startAutoSync({Duration interval = _defaultAutoSyncInterval}) {
    final alreadyRunning = _autoSyncTimer != null;
    final sameInterval = _autoSyncInterval == interval;
    if (alreadyRunning && sameInterval) {
      return;
    }

    _autoSyncTimer?.cancel();
    _autoSyncInterval = interval;
    _autoSyncTimer = Timer.periodic(_autoSyncInterval, (_) {
      unawaited(_runAutoSyncTick());
    });
    notifyListeners();
  }

  void stopAutoSync() {
    if (_autoSyncTimer == null) {
      return;
    }
    _autoSyncTimer?.cancel();
    _autoSyncTimer = null;
    notifyListeners();
  }

  void startRealtimeMapUpdates({
    Duration interval = _defaultRealtimeMapInterval,
  }) {
    final alreadyRunning = _realtimeMapTimer != null;
    final sameInterval = _realtimeMapInterval == interval;
    if (alreadyRunning && sameInterval) {
      return;
    }

    _realtimeMapTimer?.cancel();
    _realtimeMapInterval = interval;
    _realtimeMapTimer = Timer.periodic(_realtimeMapInterval, (_) {
      unawaited(_runRealtimeMapTick());
    });

    unawaited(_runRealtimeMapTick());
    notifyListeners();
  }

  void stopRealtimeMapUpdates() {
    if (_realtimeMapTimer == null) {
      return;
    }
    _realtimeMapTimer?.cancel();
    _realtimeMapTimer = null;
    notifyListeners();
  }

  Future<String> startLiveTracking({
    Duration interval = _defaultLiveTrackingInterval,
  }) async {
    if (_activeDriverId == null || _activeDriverId!.trim().isEmpty) {
      return 'No hay repartidor activo para tracking en vivo.';
    }

    final readyError = await _locationService.ensureReady();
    if (readyError != null) {
      return readyError;
    }

    final alreadyRunning = _liveTrackingTimer != null;
    final sameInterval = _liveTrackingInterval == interval;
    if (alreadyRunning && sameInterval) {
      return 'Tracking en vivo ya esta activo.';
    }

    _liveTrackingTimer?.cancel();
    _liveTrackingInterval = interval;
    _liveTrackingTimer = Timer.periodic(_liveTrackingInterval, (_) {
      unawaited(_runLiveTrackingTick());
    });
    notifyListeners();

    final socketError = await _ensureSocketConnected();
    if (socketError != null) {
      _errorMessage = socketError;
    }

    await _runLiveTrackingTick();

    return 'Tracking en vivo activado cada ${_liveTrackingInterval.inSeconds}s.';
  }

  String stopLiveTracking() {
    if (_liveTrackingTimer == null) {
      return 'Tracking en vivo no estaba activo.';
    }
    _liveTrackingTimer?.cancel();
    _liveTrackingTimer = null;
    unawaited(_disconnectSocket());
    notifyListeners();
    return 'Tracking en vivo detenido.';
  }

  Future<void> loadTracking({String? driverId, bool showLoader = true}) async {
    _activeDriverId = driverId ?? _activeDriverId;
    if (showLoader) {
      _status = ViewStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final data = await _trackingRepository
          .listTracking(driverId: _activeDriverId)
          .timeout(_requestTimeout);
      _trackingEvents
        ..clear()
        ..addAll(data);
      _status = ViewStatus.success;
    } on TimeoutException {
      _errorMessage = 'No se pudo cargar tracking a tiempo.';
      _status = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<String> createTrackingPoint({
    required String driverId,
    required double latitude,
    required double longitude,
    bool silent = false,
  }) async {
    if (!silent) {
      _status = ViewStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }

    final now = DateTime.now();
    final input = TrackingInputEntity(
      driverId: driverId,
      latitude: latitude,
      longitude: longitude,
      offlineId: 'trk-$driverId-${now.millisecondsSinceEpoch}',
      syncedFromOffline: false,
      deviceRecordedAt: now,
    );

    try {
      final created = await _trackingRepository
          .createTracking(input)
          .timeout(_requestTimeout);
      _trackingEvents.insert(0, created);
      _lastLiveTrackingAt = now;
      _status = ViewStatus.success;
      notifyListeners();
      return 'Tracking enviado al servidor.';
    } catch (error) {
      if (_shouldQueueOffline(error)) {
        await _queueStorage.enqueue(input);
        await _loadPendingCount();
        _status = ViewStatus.success;
        notifyListeners();
        return 'Sin conexion. Tracking guardado para sincronizar.';
      }
      _errorMessage = _mapError(error);
      _status = ViewStatus.error;
      notifyListeners();
      return _errorMessage ?? 'No se pudo enviar tracking.';
    }
  }

  Future<String> syncPending({bool silent = false}) async {
    if (_syncStatus == ViewStatus.loading) {
      return 'Sincronizacion en progreso.';
    }

    if (!silent) {
      _syncStatus = ViewStatus.loading;
      _syncErrorMessage = null;
      notifyListeners();
    }

    _lastSyncAttemptAt = DateTime.now();

    final queue = await _queueStorage.readQueue();
    if (queue.isEmpty) {
      _syncStatus = ViewStatus.success;
      await _loadPendingCount();
      notifyListeners();
      return 'No hay tracking pendiente.';
    }

    final remaining = <TrackingInputEntity>[];
    var synced = 0;

    for (var i = 0; i < queue.length; i++) {
      final item = queue[i].copyWith(syncedFromOffline: true);
      try {
        await _trackingRepository.createTracking(item).timeout(_requestTimeout);
        synced++;
      } catch (e) {
        if (_shouldQueueOffline(e)) {
          remaining.addAll(queue.skip(i));
          _syncErrorMessage = _mapError(e);
          break;
        }
        _syncErrorMessage = _mapError(e);
        break;
      }
    }

    await _queueStorage.writeQueue(remaining);
    await _loadPendingCount();

    if (_activeDriverId != null) {
      await loadTracking(driverId: _activeDriverId, showLoader: false);
    }

    if (remaining.isEmpty) {
      _syncStatus = ViewStatus.success;
      notifyListeners();
      return 'Sincronizacion completada. $synced eventos enviados.';
    }

    _syncStatus = ViewStatus.error;
    notifyListeners();
    return 'Se sincronizaron $synced eventos. Quedaron ${remaining.length} pendientes.';
  }

  Future<void> _runAutoSyncTick() async {
    if (_pendingCount <= 0 || _syncStatus == ViewStatus.loading) {
      return;
    }
    await syncPending(silent: true);
  }

  Future<void> _runRealtimeMapTick() async {
    if (_activeDriverId == null || _status == ViewStatus.loading) {
      return;
    }

    await loadTracking(driverId: _activeDriverId, showLoader: false);
    _lastMapRefreshAt = DateTime.now();
    notifyListeners();
  }

  Future<void> _runLiveTrackingTick() async {
    if (_liveTrackingTickInProgress || _activeDriverId == null) {
      return;
    }

    _liveTrackingTickInProgress = true;
    try {
      final point = await _locationService.getCurrentPosition().timeout(
            const Duration(seconds: 12),
          );

      final sent = await _sendViaSocket(point.latitude, point.longitude);
      if (!sent) {
        await createTrackingPoint(
          driverId: _activeDriverId!,
          latitude: point.latitude,
          longitude: point.longitude,
          silent: true,
        );
      }
    } catch (_) {
      // Ignoramos error del tick automatico; la cola offline se maneja al crear tracking.
    } finally {
      _liveTrackingTickInProgress = false;
    }
  }

  Future<bool> _sendViaSocket(double latitud, double longitud) async {
    if (_socketConnected) {
      _socketService.sendLocation(latitud: latitud, longitud: longitud);
      _lastLiveTrackingAt = DateTime.now();
      notifyListeners();
      return true;
    }

    final error = await _ensureSocketConnected();
    if (error == null && _socketConnected) {
      _socketService.sendLocation(latitud: latitud, longitud: longitud);
      _lastLiveTrackingAt = DateTime.now();
      notifyListeners();
      return true;
    }

    return false;
  }

  Future<String?> _ensureSocketConnected() async {
    if (_socketConnected) {
      return null;
    }

    final token = await _tokenStorage.readAccessToken();
    if (token == null || token.isEmpty) {
      return 'No hay token de acceso para WebSocket.';
    }

    try {
      final wsUrl = _socketService.buildWsUrl(
        apiBaseUrl: Env.baseUrl,
        token: token,
      );
      _socketService.connect(wsUrl);

      await _socketSubscription?.cancel();
      _socketSubscription = _socketService.stream?.listen(
        (_) {},
        onError: (_) {
          _socketConnected = false;
          notifyListeners();
        },
        onDone: () {
          _socketConnected = false;
          notifyListeners();
        },
      );

      _socketConnected = true;
      notifyListeners();
      return null;
    } catch (e) {
      _socketConnected = false;
      return 'No se pudo conectar al WebSocket.';
    }
  }

  Future<void> _disconnectSocket() async {
    await _socketSubscription?.cancel();
    _socketSubscription = null;
    await _socketService.disconnect();
    _socketConnected = false;
  }

  Future<void> _loadPendingCount() async {
    _pendingCount = await _queueStorage.count();
  }

  bool _shouldQueueOffline(Object error) {
    if (error is ApiException) {
      final code = error.statusCode ?? 0;
      if (code >= 400 && code < 500) {
        return false;
      }
    }
    return true;
  }

  String _mapError(Object error) {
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

  @override
  void dispose() {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = null;
    _realtimeMapTimer?.cancel();
    _realtimeMapTimer = null;
    _liveTrackingTimer?.cancel();
    _liveTrackingTimer = null;
    unawaited(_disconnectSocket());
    super.dispose();
  }
}
