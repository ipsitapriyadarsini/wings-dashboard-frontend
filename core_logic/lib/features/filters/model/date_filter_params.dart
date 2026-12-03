import 'package:equatable/equatable.dart';

import '../screen/filter_home_screen/model/models.dart';
import 'filter_date_range.dart';

/// The date range picked for a page, as the wings APIs take it.
class DateFilterParams extends Equatable {
  /// The key of a range the user picks on a calendar, not from the list.
  static const String customKey = 'custom';

  /// A preset key such as `last_month`, or [customKey]. Null leaves the range
  /// to the API, which uses its own default.
  final String? dateFilter;

  /// The two ends of a custom range, as `yyyy-MM-dd`. Null for a preset.
  final String? startDate;
  final String? endDate;

  const DateFilterParams({this.dateFilter, this.startDate, this.endDate});

  factory DateFilterParams.fromFilter(SelectedFilter filter) {
    final key = filter.selectedDateFilterKey;
    if (key != customKey) return DateFilterParams(dateFilter: key);

    final range = customRangeOf(filter);
    // A custom pick without its dates cannot be sent; the API default stands.
    if (range == null) return const DateFilterParams();
    return DateFilterParams(
      dateFilter: key,
      startDate: range.startDateApi,
      endDate: range.endDateApi,
    );
  }

  /// The custom range picked in [filter], or null when it has none.
  static FilterDateRange? customRangeOf(SelectedFilter filter) {
    final dates = filter.dateRangeSelected;
    if (dates.length < 2 || dates[0] == null || dates[1] == null) return null;
    return FilterDateRange.custom(dates[0]!, dates[1]!);
  }

  Map<String, dynamic> toJson() => {
        if (dateFilter != null) 'date_filter': dateFilter,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

  @override
  List<Object?> get props => [dateFilter, startDate, endDate];
}
