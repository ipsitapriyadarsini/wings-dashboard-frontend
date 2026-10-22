import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';

import '../../filters/model/filter_date_range.dart';
import '../../filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/utils/filter_launcher.dart';
import '../../filters/utils/filter_presets.dart';
import '../../filters/widgets/filter_header.dart';
import '../../utils/app_utils.dart';
import '../model/cafeteria_rank.dart';
import '../model/insight_item.dart';
import '../model/operations_summary.dart';
import '../model/score_trend.dart';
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

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  // Placeholder until the scorecard API is wired.
  final ScorecardSummary _scorecardSummary = ScorecardSummary(
    lastUpdatedOn: DateTime(2026, 8, 11),
    trend: ScoreTrend(
      currentScore: 91,
      maxScore: 100,
      nextUpdateOn: DateTime(2026, 8, 15),
      points: [
        ScorePoint(month: DateTime(2026, 1), score: 81),
        ScorePoint(month: DateTime(2026, 2), score: 55),
        ScorePoint(month: DateTime(2026, 3), score: 67),
        ScorePoint(month: DateTime(2026, 4), score: 29),
        ScorePoint(month: DateTime(2026, 5), score: 42),
        ScorePoint(month: DateTime(2026, 6), score: 71),
      ],
    ),
    topCafeterias: const [
      CafeteriaRank(name: 'Cafeteria Name', city: 'Bengaluru', score: 91),
      CafeteriaRank(name: 'Cafeteria Name', city: 'Bengaluru', score: 91),
      CafeteriaRank(name: 'Cafeteria Name', city: 'Bengaluru', score: 91),
    ],
    bottomCafeterias: const [
      CafeteriaRank(name: 'Cafeteria Name', city: 'Bengaluru', score: 91),
      CafeteriaRank(name: 'Cafeteria Name', city: 'Bengaluru', score: 91),
      CafeteriaRank(name: 'Cafeteria Name', city: 'Bengaluru', score: 91),
    ],
  );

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

  //TODO - Placeholder until the insights API is wired.
  final List<InsightItem> _insights = [
    for (var i = 0; i < 40; i++)
      InsightItem(
        cafeteriaName: 'Kharadi EON',
        city: 'Chennai',
        description: 'lorem ipsum dispum',
        type: InsightType.values[i % InsightType.values.length],
      ),
  ];

  @override
  Widget build(BuildContext context) {
    if (!AppUtils.isWebView(context)) {
      return MobileDashboardView(
        scorecardSummary: _scorecardSummary,
        operationsSummary: _operationsSummary,
        allInsights: _insights,
        dateLabel: FilterLauncher.dateRangeLabel(_selectedFilter),
        onOpenFilter: _openDashboardFilter,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilterHeader(
          dateLabel: FilterLauncher.dateRangeLabel(_selectedFilter),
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
                ScorecardSummarySection(summary: _scorecardSummary),
                SizedBox(height: Dimens.dimen_48),
                OperationsSummarySection(summary: _operationsSummary),
                SizedBox(height: Dimens.dimen_48),
                InsightsSection(items: _insights),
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
    }
  }
}
