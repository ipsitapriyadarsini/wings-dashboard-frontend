import 'package:core_flutter/core/ds_widgets/button/buttonTypeEnum/hb_button_type.dart';
import 'package:core_flutter/core/ds_widgets/button/widget/hb_button.dart';
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../filters/model/filter_date_range.dart';
import '../../filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/utils/filter_launcher.dart';
import '../../filters/utils/filter_presets.dart';
import '../../filters/widgets/filter_header.dart';
import '../../utils/app_utils.dart';
import '../bloc/cafe_score_bloc.dart';
import '../bloc/cafe_score_event.dart';
import '../bloc/cafe_score_state.dart';
import '../model/operations_summary.dart';
import '../model/scorecard_summary.dart';
import '../widgets/insights_section.dart';
import '../widgets/operations_summary_section.dart';
import '../widgets/scorecard_summary_section.dart';
import 'mobile_dashboard_view.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );

  // Used until the user picks a date range in the filter.
  static const String _defaultDateFilter = 'last_month';

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  final CafeScoreBloc _cafeScoreBloc = CafeScoreBloc();

  @override
  void initState() {
    super.initState();
    _loadCafeScore();
  }

  @override
  void dispose() {
    _cafeScoreBloc.close();
    super.dispose();
  }

  String get _dateFilterKey =>
      _selectedFilter.selectedDateFilterKey ?? _defaultDateFilter;

  void _loadCafeScore() {
    _cafeScoreBloc.add(GetCafeScore(
      dateFilter: _dateFilterKey,
    ));
  }

  // Placeholder until the operations API is wired.
  final OperationsSummary _operationsSummary = const OperationsSummary(
    averageRating: 4.2,
    attendance: [
      MetricValue(label: 'SM Attendance', percent: 72),
      MetricValue(label: 'Punctuality', percent: 72),
    ],
    checklist: [
      MetricValue(label: 'Checklists fill rate', percent: 72),
      MetricValue(label: 'Quality score', percent: 72),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CafeScoreBloc, CafeScoreState>(
      bloc: _cafeScoreBloc,
      builder: (context, state) {
        switch (state) {
          case CafeScoreLoading():
            return Center(child: ProgressLoader.getFullScreenLoader());
          case CafeScoreError():
            return _buildError(state.networkFailure.message);
          case CafeScoreLoaded():
            return _buildDashboard(context, state.response.toSummary());
        }
      },
    );
  }

  Widget _buildError(String message) {
    final strings = inject<StringManager>();
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Dimens.dimen_24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HBTextView(
              data: message.isNotEmpty
                  ? message
                  : strings.getText(key: 'something_went_wrong'),
              style: TextStyles.getHeadingH4Style(),
              textColor: HBColors.blackHigh,
              textAlignment: TextAlign.center,
            ),
            SizedBox(height: Dimens.dimen_16),
            HBButton(
              buttonType: ButtonType.primary,
              buttonState: ButtonState.defaultState,
              buttonSize: ButtonSize.half,
              onPressed: _loadCafeScore,
              label: strings.getText(key: 'retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    ScorecardSummary scorecardSummary,
  ) {
    if (!AppUtils.isWebView(context)) {
      return MobileDashboardView(
        scorecardSummary: scorecardSummary,
        operationsSummary: _operationsSummary,
        dateFilter: _dateFilterKey,
        dateLabel: FilterLauncher.dateRangeLabel(_selectedFilter),
        selectedFilter: _selectedFilter,
        onOpenFilter: _openDashboardFilter,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilterHeader(
          dateLabel: FilterLauncher.dateRangeLabel(_selectedFilter),
          selectedFilter: _selectedFilter,
          onOpenFilter: _openDashboardFilter,
        ),
        Padding(
          padding: EdgeInsets.only(top: Dimens.dimen_28),
          child: const Separator(separatorType: SeparatorType.single),
        ),
        SizedBox(height: Dimens.dimen_28),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: Dimens.dimen_28,
              right: Dimens.dimen_28,
              bottom: Dimens.dimen_28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ScorecardSummarySection(summary: scorecardSummary),
                SizedBox(height: Dimens.dimen_48),
                OperationsSummarySection(summary: _operationsSummary),
                SizedBox(height: Dimens.dimen_48),
                InsightsSection(dateFilter: _dateFilterKey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openDashboardFilter([ListType? initialType]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: FilterPresets.dateAndLocation(),
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.dashboard,
      dateRange: _dateRange,
      initialType: initialType,
    );
    if (updated != null && mounted) {
      setState(() => _selectedFilter = updated);
      _loadCafeScore();
    }
  }
}
