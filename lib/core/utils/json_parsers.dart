class JsonParsers {
  JsonParsers._();

  static String requiredString(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];

    if (value == null) {
      throw FormatException('Missing required field: $key');
    }

    final text = value.toString().trim();
    if (text.isEmpty) {
      throw FormatException('Field $key cannot be empty.');
    }

    return text;
  }

  static String? optionalString(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];
    if (value == null) return null;

    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int requiredInt(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];

    if (value is int) return value;
    if (value is num) return value.toInt();

    final parsed = int.tryParse(value?.toString() ?? '');
    if (parsed == null) {
      throw FormatException('Field $key must be an integer.');
    }

    return parsed;
  }

  static double requiredDouble(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];

    if (value is num) return value.toDouble();

    final parsed = double.tryParse(value?.toString() ?? '');
    if (parsed == null) {
      throw FormatException('Field $key must be numeric.');
    }

    return parsed;
  }

  static bool requiredBool(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];

    if (value is bool) return value;
    if (value is num) return value != 0;

    switch (value?.toString().trim().toLowerCase()) {
      case 'true':
      case '1':
      case 'yes':
        return true;
      case 'false':
      case '0':
      case 'no':
        return false;
      default:
        throw FormatException('Field $key must be a boolean.');
    }
  }

  static DateTime requiredDateTime(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];

    if (value is DateTime) return value;

    final parsed = DateTime.tryParse(value?.toString() ?? '');
    if (parsed == null) {
      throw FormatException(
        'Field $key must be an ISO-8601 date or date-time.',
      );
    }

    return parsed;
  }

  static DateTime? optionalDateTime(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];
    if (value == null || value.toString().trim().isEmpty) return null;

    if (value is DateTime) return value;

    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) {
      throw FormatException(
        'Field $key must be an ISO-8601 date or date-time.',
      );
    }

    return parsed;
  }

  static String toDateOnly(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
