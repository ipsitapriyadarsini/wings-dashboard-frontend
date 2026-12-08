import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../filters/model/date_filter_params.dart';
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
import '../bloc/cafe_score_bloc.dart';
import '../bloc/cafe_score_event.dart';
import '../bloc/cafe_score_state.dart';
import '../bloc/metrics_tiles_bloc.dart';
import '../bloc/metrics_tiles_event.dart';
import '../bloc/metrics_tiles_state.dart';
import '../model/dashboard_scope.dart';
import '../widgets/dashboard_error_tile.dart';
import '../widgets/dashboard_shimmer.dart';
import '../widgets/insights_section.dart';
import '../widgets/operations_summary_section.dart';
import '../widgets/scorecard_section_header.dart';
import '../widgets/scorecard_summary_section.dart';
import 'mobile_dashboard_view.dart';

/// The dashboard: the scorecards, the rating, attendance and checklist
/// panels, and the insights. Each section has its own request; the three are
/// sent together, and a section whose request fails shows a retry in its own
/// place while the others carry on.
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

  /// The score card only takes completed weeks and whole months. The API
  /// rejects the top bar's other ranges: today, yesterday, last 7 or 30 days,
  /// and a custom range of single days.
  static const Set<String> _scoreDateFilters = {
    'this_week',
    'last_week',
    'this_month',
    'last_month',
    'last_3_months',
  };

  /// Heights of the error tile that stands in for a section, close to the
  /// section's own so the page does not jump.
  static const double _scorecardsErrorHeight = 262;
  static const double _operationsErrorHeight = 172;
  static const double _compactErrorHeight = 200;

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  final CafeScoreBloc _cafeScoreBloc = CafeScoreBloc();
  final MetricsTilesBloc _metricsTilesBloc = MetricsTilesBloc();

  /// Bumped when the filters change. It keys the insights list, which sends
  /// its own request, so a new selection starts that list again.
  int _selectionId = 0;

  @override
  void initState() {
    super.initState();
    _loadCafeScore();
    _loadMetricsTiles();
  }

  @override
  void dispose() {
    _cafeScoreBloc.close();
    _metricsTilesBloc.close();
    super.dispose();
  }

  /// The top-bar date range, for the tiles and the insights. Empty until the
  /// user picks one; the API then uses its default, yesterday.
  DateFilterParams get _topBarDate =>
      DateFilterParams.fromFilter(_selectedFilter);

  /// The cities, companies and cafeterias picked in the filter, sent with
  /// all three requests.
  DashboardScope get _scope => DashboardScope.fromFilter(_selectedFilter);

  /// The top-bar range when the score card supports it. Otherwise null, and
  /// the API uses its default: the last completed week (PRD 6.1).
  String? get _scoreDateFilter {
    final picked = _selectedFilter.selectedDateFilterKey;
    return _scoreDateFilters.contains(picked) ? picked : null;
  }

  void _loadCafeScore() {
    _cafeScoreBloc.add(
      GetCafeScore(dateFilter: _scoreDateFilter, scope: _scope),
    );
  }

  void _loadMetricsTiles() {
    _metricsTilesBloc.add(GetMetricsTiles(date: _topBarDate, scope: _scope));
  }

  @override
  Widget build(BuildContext context) {
    final compact = !AppUtils.isWebView(context);
    final scorecards = _buildScorecards(compact: compact);
    final operations = _buildOperations(compact: compact);

    if (compact) {
      return MobileDashboardView(
        key: ValueKey(_selectionId),
        scorecards: scorecards,
        operations: operations,
        date: _topBarDate,
        scope: _scope,
        dateLabel: DateRangeMenu.label(_selectedFilter),
        selectedFilter: _selectedFilter,
        onPickDate: _pickDate,
        onOpenFilter: _openDashboardFilter,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilterHeader(
          dateLabel: DateRangeMenu.label(_selectedFilter),
          onPickDate: _pickDate,
          onOpenFilter: _openDashboardFilter,
          selectedFilter: _selectedFilter,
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
                scorecards,
                SizedBox(height: Dimens.dimen_56),
                operations,
                SizedBox(height: Dimens.dimen_56),
                InsightsSection(
                  key: ValueKey(_selectionId),
                  date: _topBarDate,
                  scope: _scope,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// The scorecards section for the state of the `cafe_score` request. The
  /// section's title stays while it loads and when it fails.
  Widget _buildScorecards({required bool compact}) {
    Widget titled(Widget body) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ScorecardSectionHeader(lastUpdatedOn: null, compact: compact),
            SizedBox(height: Dimens.dimen_8),
            body,
          ],
        );

    return BlocBuilder<CafeScoreBloc, CafeScoreState>(
      bloc: _cafeScoreBloc,
      builder: (context, state) => switch (state) {
        CafeScoreLoading() => titled(ScorecardSummaryShimmer(compact: compact)),
        CafeScoreError() => titled(DashboardErrorTile(
            onRetry: _loadCafeScore,
            minHeight: Dimens.getAdjustedDimen(
              compact ? _compactErrorHeight : _scorecardsErrorHeight,
            ),
          )),
        CafeScoreLoaded(:final response) => ScorecardSummarySection(
            summary: response.toSummary(),
            compact: compact,
          ),
      },
    );
  }

  /// The rating, attendance and checklist panels for the state of the
  /// `metrics_tiles` request.
  Widget _buildOperations({required bool compact}) {
    return BlocBuilder<MetricsTilesBloc, MetricsTilesState>(
      bloc: _metricsTilesBloc,
      builder: (context, state) => switch (state) {
        MetricsTilesLoading() => OperationsSummaryShimmer(compact: compact),
        MetricsTilesError() => DashboardErrorTile(
            onRetry: _loadMetricsTiles,
            minHeight: Dimens.getAdjustedDimen(
              compact ? _compactErrorHeight : _operationsErrorHeight,
            ),
          ),
        MetricsTilesLoaded(:final summary) => OperationsSummarySection(
            summary: summary,
            compact: compact,
          ),
      },
    );
  }

  Future<void> _openDashboardFilter([ListType? initialType]) async {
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

  /// Shows [filter] in the chips and sends all three requests again for it.
  void _applyFilter(SelectedFilter filter) {
    setState(() {
      _selectedFilter = filter;
      _selectionId++;
    });
    _loadCafeScore();
    _loadMetricsTiles();
  }
}
