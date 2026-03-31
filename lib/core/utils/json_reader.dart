class JsonReader {
  JsonReader._();

  static dynamic first(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      if (json.containsKey(key) && json[key] != null) {
        return json[key];
      }
    }
    return null;
  }

  static int asInt(
    Map<String, dynamic> json,
    List<String> keys, {
    int fallback = 0,
  }) {
    final value = first(json, keys);
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? fallback;
    }
    return fallback;
  }

  static int asNestedId(
    Map<String, dynamic> json,
    List<String> keys, {
    int fallback = 0,
  }) {
    final value = first(json, keys);
    if (value is Map<String, dynamic>) {
      return asInt(value, const ['id', 'pk'], fallback: fallback);
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? fallback;
    }
    return fallback;
  }

  static String asStringId(
    Map<String, dynamic> json,
    List<String> keys, {
    String fallback = '',
  }) {
    final value = first(json, keys);
    if (value == null) {
      return fallback;
    }
    if (value is Map<String, dynamic>) {
      final nested = first(value, const ['id', 'pk', 'uuid', 'uid']);
      if (nested == null) {
        return fallback;
      }
      return nested.toString();
    }
    return value.toString();
  }

  static double asDouble(
    Map<String, dynamic> json,
    List<String> keys, {
    double fallback = 0,
  }) {
    final value = first(json, keys);
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value) ?? fallback;
    }
    return fallback;
  }

  static String asString(
    Map<String, dynamic> json,
    List<String> keys, {
    String fallback = '',
  }) {
    final value = first(json, keys);
    if (value == null) {
      return fallback;
    }
    if (value is String) {
      return value;
    }
    return value.toString();
  }

  static bool asBool(
    Map<String, dynamic> json,
    List<String> keys, {
    bool fallback = false,
  }) {
    final value = first(json, keys);
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final lower = value.toLowerCase().trim();
      if (lower == 'true' || lower == '1' || lower == 'yes') {
        return true;
      }
      if (lower == 'false' || lower == '0' || lower == 'no') {
        return false;
      }
    }
    return fallback;
  }

  static DateTime asDateTime(
    Map<String, dynamic> json,
    List<String> keys, {
    DateTime? fallback,
  }) {
    final value = first(json, keys);
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? fallback ?? DateTime.now();
    }
    return fallback ?? DateTime.now();
  }

  static String asJoinedString(
    Map<String, dynamic> json,
    List<String> keys, {
    String separator = ' ',
    String fallback = '',
  }) {
    final value = first(json, keys);
    if (value is List) {
      final values = value
          .where((item) => item != null)
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
      if (values.isNotEmpty) {
        return values.join(separator);
      }
    }
    if (value != null) {
      return value.toString();
    }
    return fallback;
  }
}
