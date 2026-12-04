import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dashboard/widgets/dashboard_error_tile.dart';
import '../../filters/model/filter_date_range.dart';
import '../../filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/utils/date_range_menu.dart';
import '../../filters/utils/filter_launcher.dart';
import '../../filters/utils/filter_presets.dart';
import '../../filters/widgets/filter_header.dart';
import '../../utils/app_utils.dart';
import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_event.dart';
import '../bloc/attendance_state.dart';
import '../model/attendance_summary_model.dart';
import '../model/attendance_summary_request_params.dart';
import '../repository/attendance_repository.dart';
import '../shared/widgets/summary_cards.dart';
import '../shared/widgets/summary_shimmer.dart';
import '../widgets/attendance_display_widget.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AttendanceBloc(repository: AttendanceSummaryRepository()),
      child: const _AttendanceScreenContent(),
    );
  }
}

class _AttendanceScreenContent extends StatefulWidget {
  const _AttendanceScreenContent();

  @override
  State<_AttendanceScreenContent> createState() =>
      _AttendanceScreenContentState();
}

class _AttendanceScreenContentState extends State<_AttendanceScreenContent> {
  // No date range until the user picks one. The APIs then use yesterday,
  // which is also what the date chip shows.
  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  /// The summary and the three tables each have their own request; all four
  /// are sent together.
  @override
  void initState() {
    super.initState();
    _loadAttendanceSummary();
    _loadRankings();
  }

  /// Loads the top ten of every table. [reset] drops the rows on screen
  /// first, for when the filters have changed.
  void _loadRankings({bool reset = false}) {
    AttendanceDisplayWidget.fetchRankings(
      context.read<AttendanceBloc>(),
      AttendanceSummaryRequestParams.fromFilter(_selectedFilter),
      reset: reset,
    );
  }

  void _loadAttendanceSummary() {
    context.read<AttendanceBloc>().add(
          FetchAttendanceSummary(
            params: AttendanceSummaryRequestParams.fromFilter(_selectedFilter),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilterHeader(
          dateLabel: DateRangeMenu.label(_selectedFilter),
          selectedFilter: _selectedFilter,
          onPickDate: _pickDate,
          onOpenFilter: _openAttendanceFilter,
          scrollable: !isWeb,
          padding: isWeb
              ? EdgeInsets.only(
                  top: Dimens.dimen_24,
                  bottom: Dimens.dimen_28,
                )
              : EdgeInsets.fromLTRB(
                  Dimens.dimen_16,
                  Dimens.dimen_8,
                  Dimens.dimen_16,
                  Dimens.dimen_12,
                ),
        ),
        Separator(
          separatorType: SeparatorType.single,
          separatorColor:
              isWeb ? HBColors.grayHigh : HBColors.purpleAccentPrimary,
        ),
        Expanded(
          child: BlocBuilder<AttendanceBloc, AttendanceState>(
            builder: (context, state) {
              final scroll = SingleChildScrollView(
                padding: isWeb
                    ? EdgeInsets.only(
                        top: Dimens.dimen_28,
                        bottom: Dimens.dimen_200,
                      )
                    : EdgeInsets.fromLTRB(
                        Dimens.dimen_8,
                        Dimens.dimen_24,
                        Dimens.dimen_8,
                        Dimens.dimen_24,
                      ),
                child: _buildContent(state, compact: !isWeb),
              );
              return isWeb
                  ? scroll
                  : ColoredBox(
                      color: HBColors.secondaryBackground,
                      child: scroll,
                    );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContent(AttendanceState state, {required bool compact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSummary(state, compact: compact),
        AttendanceDisplayWidget(
          state: state,
          selectedFilter: _selectedFilter,
          compact: compact,
        ),
      ],
    );
  }

  /// The summary tiles for the state of the `attendance_summary` request.
  Widget _buildSummary(AttendanceState state, {required bool compact}) {
    // A failed request shows its error, even over an earlier range's numbers.
    if (state.summaryFailure != null) {
      return DashboardErrorTile(
        onRetry: _loadAttendanceSummary,
        minHeight: compact ? Dimens.dimen_200 : Dimens.dimen_120,
      );
    }

    // No numbers yet also covers the moment before the first request starts.
    final summary = state.summary;
    if (state.summaryLoading || summary == null) {
      return SummaryCardsShimmer(itemCount: 4, compact: compact);
    }

    return SummaryCardsWidget(
      items: _summaryItems(summary),
      compact: compact,
    );
  }

  List<SummaryCardItem> _summaryItems(AttendanceSummaryModel summary) {
    String label(String key, String fallback) =>
        summary.labels[key]?.toString() ?? fallback;

    return [
      SummaryCardItem(
        title: label('total_rosters', 'No. of Rosters'),
        value: '${summary.totalRosters}',
      ),
      SummaryCardItem.percent(
        title: label('sm_attendance_pct', 'SM Attendance'),
        value: summary.smAttendancePct,
      ),
      SummaryCardItem.percent(
        title: label('punctuality_pct', 'Punctuality'),
        value: summary.punctualityPct,
      ),
      SummaryCardItem.percent(
        title: label('no_show_pct', 'No Show'),
        value: summary.noShowPct,
      ),
    ];
  }

  Future<void> _openAttendanceFilter([ListType? initialType]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: FilterPresets.location(),
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.dashboard,
      dateRange: _dateRange,
      initialType: initialType,
    );

    if (updated != null && mounted) _applyFilter(updated);
  }

  /// Opens the menu of date ranges under the date chip.
  Future<void> _pickDate(BuildContext chipContext) async {
    final updated = await DateRangeMenu.pick(chipContext, _selectedFilter);
    if (updated != null && mounted) _applyFilter(updated);
  }

  /// Shows [filter] in the chips and reloads the summary and the tables for
  /// it.
  void _applyFilter(SelectedFilter filter) {
    setState(() => _selectedFilter = filter);
    _loadAttendanceSummary();
    _loadRankings(reset: true);
  }
}
