class DateTimeUtils {
  DateTimeUtils._();

  static DateTime? tryParse(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static String? toJsonDate(DateTime? value) => value?.toIso8601String();
}
