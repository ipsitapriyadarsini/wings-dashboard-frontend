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
import '../api/metrics_tiles_api.dart';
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

  // The score card's range until the user picks one it supports.
  static const String _defaultScoreDateFilter = 'last_month';

  /// The score card only takes whole weeks and months. The API rejects the
  /// top bar's other ranges (today, yesterday, last 7 or 30 days).
  static const Set<String> _scoreDateFilters = {
    'this_week',
    'last_week',
    'this_month',
    'last_month',
    'last_3_months',
  };

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  final CafeScoreBloc _cafeScoreBloc = CafeScoreBloc();

  /// All values are missing until the tiles API answers.
  OperationsSummary _operationsSummary = const OperationsSummary();

  /// Bumped per tiles request, so a response that arrives late is dropped.
  int _operationsRequestId = 0;

  @override
  void initState() {
    super.initState();
    _loadCafeScore();
    _loadOperationsSummary();
  }

  @override
  void dispose() {
    _cafeScoreBloc.close();
    super.dispose();
  }

  /// API key of the top-bar date range, for the tiles and the insights. Null
  /// until the user picks one; the API then uses its default, yesterday.
  String? get _topBarDateFilter => _selectedFilter.selectedDateFilterKey;

  /// The top-bar range when the score card supports it, else its default.
  String get _scoreDateFilter {
    final picked = _topBarDateFilter;
    return picked != null && _scoreDateFilters.contains(picked)
        ? picked
        : _defaultScoreDateFilter;
  }

  void _loadCafeScore() {
    _cafeScoreBloc.add(GetCafeScore(
      dateFilter: _scoreDateFilter,
    ));
  }

  /// Loads the rating, attendance and checklist tiles. They show "—" until
  /// the response arrives, and when the request fails.
  Future<void> _loadOperationsSummary() async {
    final id = ++_operationsRequestId;

    final summary = await MetricsTilesApi.fetch(dateFilter: _topBarDateFilter);
    if (!mounted || id != _operationsRequestId) return;

    setState(() => _operationsSummary = summary ?? const OperationsSummary());
  }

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
        dateFilter: _topBarDateFilter,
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
          onOpenFilter: _openDashboardFilter,
          padding: EdgeInsets.only(
            top: Dimens.dimen_24,
            bottom: Dimens.dimen_28,
          ),
        ),
        const Separator(separatorType: SeparatorType.single),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              top: Dimens.dimen_28,
              bottom: Dimens.dimen_200,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ScorecardSummarySection(summary: scorecardSummary),
                SizedBox(height: Dimens.dimen_56),
                OperationsSummarySection(summary: _operationsSummary),
                SizedBox(height: Dimens.dimen_56),
                InsightsSection(dateFilter: _topBarDateFilter),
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
      setState(() {
        _selectedFilter = updated;
        // Clears the tiles of the previous range while the new ones load.
        _operationsSummary = const OperationsSummary();
      });
      _loadCafeScore();
      _loadOperationsSummary();
    }
  }
}
