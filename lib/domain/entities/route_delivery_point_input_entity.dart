class RouteDeliveryPointInputEntity {
  const RouteDeliveryPointInputEntity({
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.order,
    this.status = 'pending',
  });

  final String address;
  final String latitude;
  final String longitude;
  final int order;
  final String status;
}
