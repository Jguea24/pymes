class RouteEntity {
  const RouteEntity({
    required this.id,
    required this.status,
    this.code,
    this.name,
    this.date,
    this.driverId,
  });

  final String id;
  final String status;
  final String? code;
  final String? name;
  final String? date;
  final String? driverId;
}
