/// Lightweight date and time formatting helpers without external package imports.
abstract final class DateFormatters {
  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static String weekdayShort(DateTime date) =>
      _shortWeekdays[date.weekday - 1];

  static String monthShort(DateTime date) => _shortMonths[date.month - 1];

  static String monthYear(DateTime date) =>
      '${_months[date.month - 1]} ${date.year}';

  static String shortDate(DateTime date) =>
      '${_shortMonths[date.month - 1]} ${date.day}, ${date.year}';

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
