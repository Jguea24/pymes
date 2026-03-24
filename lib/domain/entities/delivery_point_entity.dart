class DeliveryPointEntity {
  const DeliveryPointEntity({
    required this.id,
    required this.routeId,
    required this.customerName,
    required this.address,
    required this.status,
  });

  final int id;
  final int routeId;
  final String customerName;
  final String address;
  final String status;
}

