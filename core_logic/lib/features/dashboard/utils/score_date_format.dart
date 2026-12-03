import 'package:intl/intl.dart';

/// Date formats used on the dashboard score cards.
class ScoreDateFormat {
  ScoreDateFormat._();

  /// "15th Aug' 26"
  static String dayMonthYear(DateTime date) {
    return '${date.day}${_ordinalSuffix(date.day)} '
        '${DateFormat("MMM'' yy").format(date)}';
  }

  /// "15th Aug"
  static String dayMonth(DateTime date) {
    return '${date.day}${_ordinalSuffix(date.day)} '
        '${DateFormat('MMM').format(date)}';
  }

  /// "Jan'26"
  static String monthYear(DateTime date) {
    return DateFormat("MMM''yy").format(date);
  }

  static String _ordinalSuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }
}
