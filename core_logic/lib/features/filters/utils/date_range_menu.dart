import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_flutter/core/utility/hb_utils.dart';
import 'package:flutter/material.dart';

import '../model/date_filter_params.dart';
import '../model/filter_date_range.dart';
import '../screen/filter_home_screen/model/models.dart';

/// The date range control of a page's filter chips, the way Nexus has it: a
/// menu of ranges that opens under the date chip, with a calendar for a
/// custom range.
///
/// A range is known by its API key, which is also the key of its name in the
/// strings file.
class DateRangeMenu {
  DateRangeMenu._();

  /// The top bar's ranges, in the order of the menu.
  static const List<String> topBarRanges = [
    'today',
    'yesterday',
    'this_week',
    'last_week',
    'last_7_days',
    'this_month',
    'last_month',
    'last_30_days',
    DateFilterParams.customKey,
  ];

  /// The score card's own ranges: completed weeks and whole months only. The
  /// scorecard APIs reject the top bar's other ranges, and take a custom range
  /// only when it covers whole weeks or whole months.
  static const List<String> scoreRanges = [
    'this_week',
    'last_week',
    'this_month',
    'last_month',
    'last_3_months',
    DateFilterParams.customKey,
  ];

  /// The range the top-bar APIs use while none is picked.
  static const String topBarDefault = 'yesterday';

  /// The longest custom range the APIs take.
  static const int _customMaxSpanDays = 365;

  /// The earliest day the calendar offers: two years before today.
  static DateTime get _customMinDate {
    final now = DateTime.now();
    return DateTime(now.year - 2, now.month, now.day);
  }

  /// What the date chip reads: the name of the picked range, the two dates of
  /// a custom one, or the name of [defaultRange] while nothing is picked.
  static String label(
    SelectedFilter filter, {
    String defaultRange = topBarDefault,
  }) {
    final key = filter.selectedDateFilterKey ?? defaultRange;
    if (key == DateFilterParams.customKey) {
      final range = DateFilterParams.customRangeOf(filter);
      if (range != null) return range.customRangeDisplay;
    }
    return inject<StringManager>().getText(key: key);
  }

  /// Shows [ranges] in a menu under the date chip, whose context is
  /// [chipContext], and a calendar when the custom range is picked. Returns
  /// [filter] with the new range, or null when the menu or the calendar was
  /// dismissed.
  ///
  /// [wholeWeeks] is for the score card: a custom range is then made to cover
  /// whole weeks or whole months, as the score APIs need.
  static Future<SelectedFilter?> pick(
    BuildContext chipContext,
    SelectedFilter filter, {
    List<String> ranges = topBarRanges,
    bool wholeWeeks = false,
  }) async {
    final picked = await _showMenu(chipContext, ranges);
    if (picked == null) return null;

    var customDates = const <DateTime?>[];
    if (picked == DateFilterParams.customKey) {
      if (!chipContext.mounted) return null;
      final range = await _pickCustomRange(
        chipContext,
        current: DateFilterParams.customRangeOf(filter),
        wholeWeeks: wholeWeeks,
      );
      if (range == null) return null;
      customDates = [range.startDate, range.endDate];
    }

    // `copyWith` leaves the filter options' API response behind.
    return filter.copyWith()
      ..responseObject = filter.responseObject
      ..selectedDateFilterKey = picked
      ..dateRangeSelected = customDates;
  }

  static Future<String?> _showMenu(
    BuildContext chipContext,
    List<String> ranges,
  ) {
    final strings = inject<StringManager>();
    // The menu goes on the root navigator, over the whole window, so the
    // chip is measured against that and not against the page inside the
    // app's shell.
    final navigator = Navigator.of(chipContext, rootNavigator: true);
    final window = navigator.overlay!.context.findRenderObject() as RenderBox;
    final chip = chipContext.findRenderObject() as RenderBox;
    final chipRect =
        chip.localToGlobal(Offset.zero, ancestor: window) & chip.size;

    return showMenu<String>(
      context: chipContext,
      useRootNavigator: true,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(
          chipRect.left,
          chipRect.bottom + Dimens.dimen_4,
          chipRect.width,
          0,
        ),
        Offset.zero & window.size,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.dimen_8),
      ),
      color: HBColors.whitePrimary,
      items: [
        for (final range in ranges)
          PopupMenuItem<String>(
            value: range,
            child: HBTextView(
              data: strings.getText(key: range),
              style: TextStyles.getSubHeadingS3Style(),
              textColor: HBColors.blackHigh,
            ),
          ),
      ],
    );
  }

  /// A calendar for a range of days up to today, opened on [current] when a
  /// custom range is already picked. Returns null when it is dismissed, and
  /// when the range cannot be used: longer than the APIs take or, with
  /// [wholeWeeks], without a completed week in it.
  static Future<FilterDateRange?> _pickCustomRange(
    BuildContext context, {
    FilterDateRange? current,
    bool wholeWeeks = false,
  }) async {
    final strings = inject<StringManager>();
    final today = DateUtils.dateOnly(DateTime.now());

    final days = await showCalendarDatePicker2Dialog(
      context: context,
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.range,
        firstDate: _customMinDate,
        // A score covers completed days only, so its range ends by yesterday.
        lastDate: wholeWeeks ? DateUtils.addDaysToDate(today, -1) : today,
        // The score card's weeks run Monday to Sunday.
        firstDayOfWeek: wholeWeeks ? DateTime.monday : null,
      ),
      value: [if (current != null) ...[current.startDate, current.endDate]],
      dialogSize: Size(Dimens.dimen_325, Dimens.dimen_400),
      borderRadius: BorderRadius.circular(Dimens.dimen_15),
      dialogBackgroundColor: HBColors.whitePrimary,
    );
    if (days == null || days.isEmpty || days[0] == null) return null;

    final start = days[0]!;
    // One tap picks a single day.
    final end = days.length > 1 && days[1] != null ? days[1]! : start;

    var range = FilterDateRange.custom(start, end);
    if (wholeWeeks) {
      final scoreRange = _wholeWeeksOrMonths(start, end, today);
      if (scoreRange == null) {
        HbUtils.showToast(strings.getText(key: 'score_range_no_week'));
        return null;
      }
      if (!DateUtils.isSameDay(scoreRange.startDate, start) ||
          !DateUtils.isSameDay(scoreRange.endDate, end)) {
        HbUtils.showToast(strings.getText(key: 'score_range_adjusted'));
      }
      range = scoreRange;
    }

    if (range.endDate.difference(range.startDate).inDays > _customMaxSpanDays) {
      HbUtils.showToast(strings.getText(key: 'date_range_max_365'));
      return null;
    }
    return range;
  }

  /// [start] to [end] as the score APIs take a custom range: left alone when
  /// it is whole calendar months, otherwise widened to whole weeks, Monday to
  /// Sunday. A week that has not ended by [today] has no score yet, so the
  /// range stops at the last one that has. Null when that leaves no week.
  static FilterDateRange? _wholeWeeksOrMonths(
    DateTime start,
    DateTime end,
    DateTime today,
  ) {
    final lastOfEndMonth = DateTime(end.year, end.month + 1, 0);
    if (start.day == 1 && end.day == lastOfEndMonth.day) {
      return FilterDateRange.custom(start, end);
    }

    final monday =
        DateUtils.addDaysToDate(start, DateTime.monday - start.weekday);
    var sunday = DateUtils.addDaysToDate(end, DateTime.sunday - end.weekday);
    while (!sunday.isBefore(today)) {
      sunday = DateUtils.addDaysToDate(sunday, -DateTime.daysPerWeek);
    }
    return sunday.isBefore(monday)
        ? null
        : FilterDateRange.custom(monday, sunday);
  }
}
