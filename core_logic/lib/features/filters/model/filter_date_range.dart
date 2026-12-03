// ignore_for_file: depend_on_referenced_packages

import 'package:core_flutter/core/utility/date_time_util.dart';

import 'date_option_type.dart';

/// Week starts Monday (`thisWeek` / `lastWeek` are Mon-Sun).
class FilterDateRange {
  final DateTime startDate;
  final DateTime endDate;
  final DateOptionType optionType;

  const FilterDateRange({
    required this.startDate,
    required this.endDate,
    required this.optionType,
  });

  factory FilterDateRange.today() {
    final today = _todayMidnight();
    return FilterDateRange(
      startDate: today,
      endDate: today,
      optionType: DateOptionType.today,
    );
  }

  factory FilterDateRange.yesterday() {
    final yesterday = _todayMidnight().subtract(const Duration(days: 1));
    return FilterDateRange(
      startDate: yesterday,
      endDate: yesterday,
      optionType: DateOptionType.yesterday,
    );
  }

  factory FilterDateRange.thisWeek() {
    final today = _todayMidnight();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return FilterDateRange(
      startDate: monday,
      endDate: today,
      optionType: DateOptionType.thisWeek,
    );
  }

  factory FilterDateRange.lastWeek() {
    final today = _todayMidnight();
    final currentWeekMonday = today.subtract(Duration(days: today.weekday - 1));
    final lastWeekMonday = currentWeekMonday.subtract(const Duration(days: 7));
    final lastWeekSunday = lastWeekMonday.add(const Duration(days: 6));
    return FilterDateRange(
      startDate: lastWeekMonday,
      endDate: lastWeekSunday,
      optionType: DateOptionType.lastWeek,
    );
  }

  factory FilterDateRange.last7Days() {
    final today = _todayMidnight();
    return FilterDateRange(
      startDate: today.subtract(const Duration(days: 6)),
      endDate: today,
      optionType: DateOptionType.last7Days,
    );
  }

  factory FilterDateRange.thisMonth() {
    final today = _todayMidnight();
    return FilterDateRange(
      startDate: DateTime(today.year, today.month, 1),
      endDate: today,
      optionType: DateOptionType.thisMonth,
    );
  }

  factory FilterDateRange.lastMonth() {
    final today = _todayMidnight();
    final lastMonthStart = DateTime(today.year, today.month - 1, 1);
    final lastMonthEnd = DateTime(today.year, today.month, 0);
    return FilterDateRange(
      startDate: lastMonthStart,
      endDate: lastMonthEnd,
      optionType: DateOptionType.lastMonth,
    );
  }

  factory FilterDateRange.last30Days() {
    final today = _todayMidnight();
    return FilterDateRange(
      startDate: today.subtract(const Duration(days: 29)),
      endDate: today,
      optionType: DateOptionType.last30Days,
    );
  }

  /// The dates the top-bar preset with API key [key] stands for today, or
  /// null when [key] is not one of them.
  static FilterDateRange? forPreset(String? key) {
    switch (key) {
      case 'today':
        return FilterDateRange.today();
      case 'yesterday':
        return FilterDateRange.yesterday();
      case 'this_week':
        return FilterDateRange.thisWeek();
      case 'last_week':
        return FilterDateRange.lastWeek();
      case 'last_7_days':
        return FilterDateRange.last7Days();
      case 'this_month':
        return FilterDateRange.thisMonth();
      case 'last_month':
        return FilterDateRange.lastMonth();
      case 'last_30_days':
        return FilterDateRange.last30Days();
    }
    return null;
  }

  factory FilterDateRange.custom(DateTime start, DateTime end) {
    return FilterDateRange(
      startDate: start,
      endDate: end,
      optionType: DateOptionType.custom,
    );
  }

  String get startDateApi => _toApiFormat(startDate);
  String get endDateApi => _toApiFormat(endDate);

  /// Format `01st Jun'25 - 30th Jun'25`, or one date for a single day. Preset
  /// options use localized label via `StringManager` instead.
  String get customRangeDisplay {
    final start = DateTimeUtil.getDateWithSuffix(startDate);
    if (DateTimeUtil.isSameDay(startDate, endDate)) return start;
    final end = DateTimeUtil.getDateWithSuffix(endDate);
    return '$start - $end';
  }

  static DateTime _todayMidnight() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static String _toApiFormat(DateTime date) {
    return DateTimeUtil.getFormattedStringFromDate(
        date, DateTimeConstants.yyyyMmDd);
  }
}
