import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/entities/tracking_input_entity.dart';

class TrackingQueueStorage {
  TrackingQueueStorage() : _storage = const FlutterSecureStorage();

  static const _queueKey = 'tracking_offline_queue';

  final FlutterSecureStorage _storage;

  Future<List<TrackingInputEntity>> readQueue() async {
    final raw = await _storage.read(key: _queueKey);
    if (raw == null || raw.isEmpty) {
      return <TrackingInputEntity>[];
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return <TrackingInputEntity>[];
    }

    return decoded
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .map(TrackingInputEntity.fromJson)
        .toList();
  }

  Future<void> writeQueue(List<TrackingInputEntity> queue) {
    final encoded = jsonEncode(queue.map((item) => item.toJson()).toList());
    return _storage.write(key: _queueKey, value: encoded);
  }

  Future<void> enqueue(TrackingInputEntity input) async {
    final queue = await readQueue();
    final offlineId = input.offlineId;

    if (offlineId != null &&
        queue.any((item) => item.offlineId != null && item.offlineId == offlineId)) {
      return;
    }

    queue.add(input);
    await writeQueue(queue);
  }

  Future<int> count() async {
    final queue = await readQueue();
    return queue.length;
  }

  Future<void> clear() {
    return _storage.delete(key: _queueKey);
  }
}
