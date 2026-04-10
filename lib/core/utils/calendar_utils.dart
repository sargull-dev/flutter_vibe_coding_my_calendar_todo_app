class CalendarUtils {
  static DateTime get startOfDay =>
      DateTime.now().copyWith(hour: 0, minute: 0, second: 0, millisecond: 0);

  static DateTime get endOfDay => DateTime.now().copyWith(
    hour: 23,
    minute: 59,
    second: 59,
    millisecond: 999,
  );

  static ({DateTime start, DateTime end}) getMonthRange(DateTime date) {
    return (
      start: DateTime(date.year, date.month, 1),
      end: DateTime(date.year, date.month + 1, 0),
    );
  }

  static bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
