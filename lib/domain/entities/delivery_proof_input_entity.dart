class DeliveryProofInputEntity {
  const DeliveryProofInputEntity({
    required this.deliveryPointId,
    required this.status,
    this.imagePath,
    this.signaturePath,
    this.offlineId,
    this.syncedFromOffline = false,
    this.deviceRecordedAt,
  });

  final String deliveryPointId;
  final String status;
  final String? imagePath;
  final String? signaturePath;
  final String? offlineId;
  final bool syncedFromOffline;
  final DateTime? deviceRecordedAt;
}
