class EntregasQueryBuilder {
  EntregasQueryBuilder._();

  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );

  static Map<String, dynamic> build({
    String? deliveryPointId,
    String? status,
  }) {
    final query = <String, dynamic>{};

    final normalizedPoint = deliveryPointId?.trim();
    if (normalizedPoint != null && _uuidRegex.hasMatch(normalizedPoint)) {
      query['delivery_point'] = normalizedPoint;
    }

    final normalizedStatus = status?.trim();
    if (normalizedStatus != null && normalizedStatus.isNotEmpty) {
      query['status'] = normalizedStatus;
    }

    return query;
  }

  static bool isValidDeliveryPointUuid(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return false;
    }
    return _uuidRegex.hasMatch(normalized);
  }
}